import QtQuick
import SmoothUI.impl

Connections {
    required property Item item
    target: item

    function onVisibleChanged() {
        if (item.visible)
            item.SmoothUI.reportComponentOpened("opened")
        else
            item.SmoothUI.reportComponentClosed()
    }

    Component.onCompleted: onVisibleChanged()
}
