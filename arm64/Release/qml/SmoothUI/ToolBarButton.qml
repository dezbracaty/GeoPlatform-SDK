import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import SmoothUI.Controls
import SmoothUI.impl

IconButton {
    id: control

    // TMenuItem 数据绑定
    property var menuItem: null

    // 是否有下拉菜单
    property bool hasMenu: menuItem ? menuItem.isMenu : false

    // 图标源
    property string iconName: menuItem ? menuItem.iconSource : ""

    // 提示文本
    property string tooltipText: !menuItem ? "" : menuItem.otherData === "menu-translation"
                                 ? qsTranslate("MenuData", menuItem.text) : menuItem.text

    // 动作码
    property string actionCode: menuItem ? menuItem.actionCode : ""

    // 是否显示下拉箭头
    property bool showDropdownArrow: hasMenu

    // 按钮尺寸
    property int buttonSize: Theme.toolbarButtonSize

    implicitWidth: showDropdownArrow ? buttonSize + dropdownArrow.width + 4 : buttonSize
    implicitHeight: buttonSize

    // 图标设置
    icon.source: iconName ? FluentIcons["graph_" + iconName] ?? "" : ""
    icon.width: 18
    icon.height: 18

    // 启用状态
    enabled: menuItem ? menuItem.enabled : true

    // ToolTip
    ToolTip.visible: hovered && tooltipText.length > 0
    ToolTip.text: tooltipText
    ToolTip.delay: 500

    // 下拉箭头
    Icon {
        id: dropdownArrow
        visible: control.showDropdownArrow
        anchors.right: parent.right
        anchors.rightMargin: 2
        anchors.verticalCenter: parent.verticalCenter
        source: FluentIcons.graph_ChevronDown
        width: 10
        height: 10
        color: control.SmoothUI.textColor
    }

    // 下拉菜单
    Menu {
        id: dropdownMenu
        visible: false
        y: control.height + 2

        subMenuModel: {
            if (control.menuItem && control.menuItem.isMenu) {
                return control.menuItem.items;
            }
            return [];
        }
    }

    // 点击处理
    onClicked: {
        if (hasMenu) {
            // 显示下拉菜单
            dropdownMenu.popup(0, control.height + 2);
        } else if (menuItem) {
            // 触发动作
            menuItem.onTriggered();
        }
    }
}
