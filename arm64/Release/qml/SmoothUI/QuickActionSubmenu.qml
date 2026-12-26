import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts
import SmoothUI.Controls
import SmoothUI.impl

/**
 * QuickActionSubmenu - 子菜单组件（递归支持多级）
 */
Popup {
    id: submenu

    SmoothUI.theme: Theme.of(submenu)

    property var menuItems: []
    property var parentMenu: null
    property var ownerMenu: null
    property var currentSubmenu: null
    property bool takeKeyboardFocus: false

    readonly property bool compact: parentMenu ? parentMenu.compact === true : false
    readonly property font commandFont: compact ? parentMenu.commandFont : Typography.body

    width: compact ? parentMenu.compactWidth(menuItems, 140, leftPadding + rightPadding) : 240
    implicitHeight: contentColumn.implicitHeight + topPadding + bottomPadding
    padding: 4
    topPadding: compact ? 4 : 6
    bottomPadding: compact ? 4 : 6

    modal: false
    focus: takeKeyboardFocus
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

    background: Rectangle {
        radius: submenu.compact ? Theme.popupRadius : submenu.SmoothUI.radius
        color: submenu.SmoothUI.theme.res.popupBackgroundColor
        border.color: submenu.SmoothUI.theme.res.popupBorderColor
        border.width: 1

        Shadow {
            radius: parent.radius
        }
    }

    onClosed: {
        closeSubmenu()
    }

    onAboutToShow: selectFirstItem()
    onOpened: {
        if (takeKeyboardFocus) focusMenuList()
    }
    onMenuItemsChanged: selectFirstItem()

    function toArray(items) {
        if (!items) return []
        if (Array.isArray(items)) return items
        if (typeof items.length === 'number') {
            var arr = []
            for (var i = 0; i < items.length; i++) {
                arr.push(items[i])
            }
            return arr
        }
        return []
    }

    function closeSubmenu() {
        if (currentSubmenu) {
            currentSubmenu.close()
            currentSubmenu.destroy()
            currentSubmenu = null
        }
    }

    function focusMenuList() {
        Qt.callLater(function() {
            if (submenu.visible) contentColumn.forceActiveFocus()
        })
    }

    function restoreKeyboardFocus() {
        focusMenuList()
    }

    function isSelectableIndex(index) {
        var items = toArray(menuItems)
        if (index < 0 || index >= items.length) return false

        var item = items[index]
        return item && item.separator !== true && item.enabled !== false
    }

    function selectFirstItem() {
        var items = toArray(menuItems)
        submenuListView.currentIndex = -1
        for (var i = 0; i < items.length; i++) {
            if (isSelectableIndex(i)) {
                submenuListView.currentIndex = i
                submenuListView.positionViewAtIndex(i, ListView.Contain)
                return
            }
        }
    }

    function moveSelection(direction) {
        var items = toArray(menuItems)
        var count = items.length
        if (count === 0) {
            submenuListView.currentIndex = -1
            return
        }

        var start = submenuListView.currentIndex
        if (start < 0 || start >= count) {
            start = direction > 0 ? -1 : 0
        }

        for (var offset = 1; offset <= count; offset++) {
            var index = (start + direction * offset) % count
            if (index < 0) index += count
            if (isSelectableIndex(index)) {
                closeSubmenu()
                submenuListView.currentIndex = index
                submenuListView.positionViewAtIndex(index, ListView.Contain)
                return
            }
        }
    }

    function activateCurrentItem() {
        var index = submenuListView.currentIndex
        if (!isSelectableIndex(index)) return

        var item = toArray(menuItems)[index]
        if (item.isMenu) {
            var delegateItem = submenuListView.itemAtIndex(index)
            if (delegateItem) openSubmenu(item, delegateItem, true)
        } else {
            triggerItem(item)
        }
    }

    function closeAndRestoreOwnerFocus() {
        close()
        if (ownerMenu && ownerMenu.restoreKeyboardFocus) {
            ownerMenu.restoreKeyboardFocus()
        }
    }

    // 缓存的子菜单组件（避免每次都创建）
    property var _submenuComponent: null

    function getSubmenuComponent() {
        if (!_submenuComponent) {
            _submenuComponent = Qt.createComponent("QuickActionSubmenu.qml")
        }
        return _submenuComponent
    }

    function openSubmenu(menuItem, delegateItem, takeFocus) {
        if (!menuItem || !menuItem.items) return

        closeSubmenu()

        var component = getSubmenuComponent()
        if (component.status === Component.Ready) {
            currentSubmenu = component.createObject(submenu, {
                menuItems: menuItem.items,
                parentMenu: submenu.parentMenu || submenu,
                ownerMenu: submenu,
                takeKeyboardFocus: takeFocus === true
            })

            if (currentSubmenu) {
                if (compact) {
                    parentMenu.positionSubmenu(currentSubmenu, delegateItem, submenu)
                } else {
                    const globalPos = delegateItem.mapToGlobal(delegateItem.width - 3, 0)
                    const popupPos = submenu.parent.mapFromGlobal(globalPos.x, globalPos.y)
                    currentSubmenu.x = popupPos.x
                    currentSubmenu.y = popupPos.y
                }
                currentSubmenu.open()
            }
        } else if (component.status === Component.Error) {
            console.error("QuickActionSubmenu: Failed to create submenu component:", component.errorString())
        }
    }

    function triggerItem(item) {
        if (item && !item.isMenu && item.enabled !== false) {
            submenu.close()
            if (parentMenu) {
                parentMenu.close()
            }
            item.onTriggered()
        }
    }

    contentItem: Column {
        id: contentColumn
        width: parent.width
        spacing: 0
        focus: submenu.takeKeyboardFocus

        Keys.onUpPressed: submenu.moveSelection(-1)
        Keys.onDownPressed: submenu.moveSelection(1)
        Keys.onReturnPressed: submenu.activateCurrentItem()
        Keys.onEnterPressed: submenu.activateCurrentItem()
        Keys.onLeftPressed: submenu.closeAndRestoreOwnerFocus()
        Keys.onEscapePressed: submenu.closeAndRestoreOwnerFocus()

        ListView {
            id: submenuListView
            width: parent.width
            height: Math.min(contentHeight, submenu.compact
                             ? Math.max(0, submenu.parentMenu.windowHeightLimit
                                        - submenu.topPadding - submenu.bottomPadding)
                             : 400)
            model: submenu.toArray(submenu.menuItems)
            clip: true
            ScrollBar.vertical: ScrollBar {}
            boundsBehavior: ListView.StopAtBounds
            currentIndex: -1
            keyNavigationEnabled: false

            delegate: Item {
                id: delegateItem
                width: submenuListView.width
                // 与 MenuItem.qml 对齐：background implicitHeight: 40
                height: isSeparator ? (submenu.compact ? 7 : 9)
                                   : (submenu.compact ? Math.max(Theme.compactControlHeight, commandLabel.implicitHeight + 8) : 40)

                required property var modelData
                required property int index

                property var itemData: modelData
                property bool isSeparator: itemData ? (itemData.separator === true) : false
                property bool hasSubmenu: itemData ? (itemData.isMenu === true) : false
                property string itemText: !itemData ? "" : itemData.otherData === "menu-translation"
                                          ? qsTranslate("MenuData", itemData.text) : (itemData.text || "")
                property var itemIcon: itemData && itemData.iconSource ? (FluentIcons[itemData.iconSource] || "") : ""
                property bool itemEnabled: itemData ? (itemData.enabled !== false) : true
                property bool isSelected: submenuListView.currentIndex === index && !isSeparator

                // 分隔符
                Rectangle {
                    visible: isSeparator
                    width: parent.width - 16
                    height: 1
                    anchors.centerIn: parent
                    color: submenu.SmoothUI.theme.res.dividerStrokeColorDefault
                    opacity: 0.6
                }

                // 菜单项
                Rectangle {
                    id: itemBackground
                    visible: !isSeparator
                    anchors.fill: parent
                    anchors.margins: submenu.compact ? submenu.parentMenu.compactHighlightInset : 3
                    radius: submenu.compact ? 5 : Theme.controlRadius
                    color: delegateItem.isSelected ?
                           submenu.SmoothUI.theme.res.subtleFillColorSecondary :
                           "transparent"

                    // 计算文本颜色 - 使用与 MenuItem.qml 相同的方式
                    property color textColor: itemEnabled ?
                                              submenu.SmoothUI.theme.res.textFillColorPrimary :
                                              submenu.SmoothUI.theme.res.textFillColorDisabled

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: submenu.compact ? submenu.parentMenu.compactRowInset : 10
                        anchors.rightMargin: submenu.compact ? submenu.parentMenu.compactRowEndInset : 10
                        spacing: submenu.compact ? submenu.parentMenu.compactSpacing : 6

                        // 使用 IconLabel 与 MenuItem.qml 完全一致
                        IconLabel {
                            id: commandLabel
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.alignment: Qt.AlignVCenter
                            spacing: submenu.compact ? submenu.parentMenu.compactSpacing : 6
                            wrappedTextWidth: submenu.compact
                                              ? Math.max(1, width - (itemIcon ? icon.width + spacing : 0))
                                              : 0
                            display: Button.TextBesideIcon
                            alignment: Qt.AlignLeft | Qt.AlignVCenter
                            icon.source: itemIcon
                            icon.width: submenu.compact ? submenu.parentMenu.compactIconSize : 16
                            icon.height: submenu.compact ? submenu.parentMenu.compactIconSize : 16
                            icon.color: itemBackground.textColor
                            text: itemText
                            font: submenu.commandFont
                            color: itemBackground.textColor
                            iconFamily: FluentIcons.fontLoader.name
                        }

                        // 子菜单箭头 - 与 MenuItem.qml 完全一致
                        Icon {
                            visible: hasSubmenu
                            source: FluentIcons.graph_ChevronRight
                            width: submenu.compact ? submenu.parentMenu.compactIconSize : 16
                            height: width
                            color: itemBackground.textColor
                            family: FluentIcons.fontLoader.name
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }

                    MouseArea {
                        id: itemMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: itemEnabled
                        cursorShape: itemEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        acceptedButtons: Qt.LeftButton

                        // Hover 定时器 - 移到 MouseArea 内部
                        Timer {
                            id: hoverTimer
                            interval: 200
                            repeat: false
                            onTriggered: {
                                if (itemMouseArea.containsMouse && hasSubmenu && itemData) {
                                    submenu.openSubmenu(itemData, delegateItem)
                                }
                            }
                        }

                        onContainsMouseChanged: {
                            if (containsMouse) {
                                submenuListView.currentIndex = index
                                // 鼠标进入
                                if (hasSubmenu) {
                                    hoverTimer.start()
                                } else {
                                    // 非子菜单项，关闭已打开的子菜单
                                    submenu.closeSubmenu()
                                }
                            } else {
                                // 鼠标离开
                                hoverTimer.stop()
                            }
                        }

                        onClicked: {
                            if (hasSubmenu) {
                                submenu.openSubmenu(itemData, delegateItem, false)
                            } else if (itemData) {
                                submenu.triggerItem(itemData)
                            }
                        }
                    }
                }
            }
        }
    }
}
