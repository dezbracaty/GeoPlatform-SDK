import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import SmoothUI.Controls
import SmoothUI.impl

/**
 * RibbonPanel - Ribbon 工具面板
 *
 * 包含一组相关工具按钮，底部显示面板标题
 * 自动将按钮按大小分组布局
 */
Item {
    id: control
    SmoothUI.theme: Theme.of(control)

    // 面板数据
    property var panelData: ({})

    // 面板标题
    property string title: panelData.title || ""

    // 面板项目
    property var items: panelData.items || []

    // 按钮配置
    property int largeButtonHeight: 66
    property int smallButtonHeight: 20
    property int panelSpacing: 2

    // 标题区域高度
    property int titleHeight: 18

    // 内容区域高度（大按钮和小按钮网格共用）
    property int contentHeight: largeButtonHeight

    implicitWidth: contentRow.implicitWidth + 16
    implicitHeight: contentHeight + titleHeight + 6

    // 分离大按钮和小按钮
    property var largeItems: {
        var result = []
        for (var i = 0; i < items.length; i++) {
            if (items[i].size === "large") {
                result.push(items[i])
            }
        }
        return result
    }

    property var smallItems: {
        var result = []
        for (var i = 0; i < items.length; i++) {
            if (items[i].size !== "large") {
                result.push(items[i])
            }
        }
        return result
    }

    // 主布局
    Column {
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        anchors.topMargin: 2
        anchors.bottomMargin: 2
        spacing: 0

        // 工具按钮区域 - 使用 Row 确保顶部对齐
        Row {
            id: contentRow
            height: control.contentHeight
            spacing: control.panelSpacing

            // 大按钮区域
            Repeater {
                model: control.largeItems

                RibbonButton {
                    itemData: modelData
                    sizeMode: "large"
                    height: control.contentHeight
                    anchors.top: parent.top
                }
            }

            // 小按钮网格（3行）- 顶部对齐
            Column {
                id: smallButtonColumn
                visible: control.smallItems.length > 0
                height: control.contentHeight
                spacing: 2

                // 计算每行需要多少列
                property int columnCount: Math.ceil(control.smallItems.length / 3)

                // 第一行
                Row {
                    spacing: 2
                    Repeater {
                        model: {
                            var result = []
                            for (var i = 0; i < control.smallItems.length; i += 3) {
                                if (i < control.smallItems.length) {
                                    result.push(control.smallItems[i])
                                }
                            }
                            return result
                        }
                        RibbonButton {
                            itemData: modelData
                            sizeMode: "small"
                            height: control.smallButtonHeight
                        }
                    }
                }

                // 第二行
                Row {
                    spacing: 2
                    Repeater {
                        model: {
                            var result = []
                            for (var i = 1; i < control.smallItems.length; i += 3) {
                                if (i < control.smallItems.length) {
                                    result.push(control.smallItems[i])
                                }
                            }
                            return result
                        }
                        RibbonButton {
                            itemData: modelData
                            sizeMode: "small"
                            height: control.smallButtonHeight
                        }
                    }
                }

                // 第三行
                Row {
                    spacing: 2
                    Repeater {
                        model: {
                            var result = []
                            for (var i = 2; i < control.smallItems.length; i += 3) {
                                if (i < control.smallItems.length) {
                                    result.push(control.smallItems[i])
                                }
                            }
                            return result
                        }
                        RibbonButton {
                            itemData: modelData
                            sizeMode: "small"
                            height: control.smallButtonHeight
                        }
                    }
                }
            }
        }

        // 面板标题
        Item {
            width: parent.width
            height: control.titleHeight

            Label {
                anchors.centerIn: parent
                text: control.title
                font: Typography.caption
                color: control.SmoothUI.theme.res.textFillColorSecondary
            }
        }
    }

    // 右侧分隔线
    Rectangle {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: 8
        anchors.bottomMargin: 8
        width: 1
        color: control.SmoothUI.theme.res.dividerStrokeColorDefault
    }
}
