/*!
\qmltype MenuBar
\inqmlmodule SmoothUI
\brief A Fluent-styled menu bar for top-level menus.

Wraps \l T.MenuBar with SmoothUI theme integration.
Arranges MenuBarItem delegates horizontally with spacing.
*/
import QtQuick
import QtQuick.Templates as T
import SmoothUI
import SmoothUI.Controls
import SmoothUI.impl
T.MenuBar {
    id: control

    // 🆕 添加 groupName 属性
    property string groupName: "Menu"
    property var menusModel: []

    SmoothUI.theme: Theme.of(control)
    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)
    delegate: MenuBarItem { }
    spacing: 8
    contentItem: Row {
        spacing: control.spacing
        Repeater {  // workaround for https://bugreports.qt.io/browse/QTBUG-68464
            model: control.contentModel
        }
    }
    background: Item {
        implicitHeight: 40
    }

    // 监听环境切换，自动刷新菜单
    Connections {
        target: MenuData
        function onEnvironmentChanged(newEnvironment) {
            control.refreshMenus()
        }
    }

    // 刷新菜单方法
    function refreshMenus() {
        var group = MenuData.getGroup(groupName)
        // 先清空再设置，强制触发 Instantiator 更新
        menusModel = []
        menusModel = group ? group.items : []
    }

    // 🆕 初始化时加载菜单
    Component.onCompleted: {
        refreshMenus()
    }
    Instantiator {
            property var isMenu: false

            model: control.menusModel

            delegate:
            Menu {
                id: menuitem
                title: modelData.text

                // 存储顶级菜单的图标和显示模式信息（直接从 TMenuItem 获取）
                property string topLevelIconSource: modelData.iconSource || ""
                property string topLevelDisplayMode: modelData.displayMode || "TextOnly"

                isMenu:
                {
                    // console.log("Top Level Menu isMenu: ", modelData,modelData.text,modelData.isMenu)
                    return modelData.isMenu
                }
                Instantiator {
                    model: modelData.items

                    delegate: QtObject {
                        Component.onCompleted: {
                            // console.log("delegate: Component.onCompleted",modelData.separator, modelData.isMenu, modelData,modelData.text,"My items",modelData.items)
                            if (modelData.separator) {
                                // 创建分隔符
                                let newSeparator = menuSeparatorDelegate.createObject(menuitem.contentItem);
                                menuitem.addItem(newSeparator);
                            } else if (modelData.isMenu) {
                                let newMenu = menuDelegate.createObject(menuitem.contentItem, {
                                    title: Qt.binding(function() {
                                        return modelData.otherData === "menu-translation"
                                            ? qsTranslate("MenuData", modelData.text) : modelData.text
                                    }),
                                    iconSource: FluentIcons[modelData.iconSource],
                                    subMenuModel: modelData.items,
                                });
                                menuitem.addMenu(newMenu);
                            } else {
                                let newItem = menuItemDelegate.createObject(menuitem.contentItem, {
                                    localIconSource: FluentIcons[modelData.iconSource] ? FluentIcons[modelData.iconSource] : "",
                                    tmenu: modelData
                                });
                                menuitem.addItem(newItem);
                            }
                        }
                    }

                    Component {
                        id: menuDelegate

                        Menu {
                        }
                    }
                    Component {
                        id: menuItemDelegate

                        MenuItem {
                        }
                    }
                    Component {
                        id: menuSeparatorDelegate

                        MenuSeparator {
                        }
                    }
                }
            }

            onObjectAdded: (index, object) => 
            {
                if( object.isMenu)
                    control.addMenu(object)
            }
            onObjectRemoved: (index, object) => 
            {
                if( object.isMenu)
                    control.removeMenu(object)
            }
        }
}
