import QtQuick
import QtQuick.Window
import SmoothUI.impl

Window {
    id: control

    property bool lifecycleReady: true
    property string lifecycleOpenEvent: "opened"

    WindowLifecycle {
        window: control
        interactionReady: control.lifecycleReady
        openEvent: control.lifecycleOpenEvent
    }
}
