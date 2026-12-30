import QtQuick
import QtQuick.Window
import SmoothUI.impl

Connections {
    required property Window window
    property bool interactionReady: true
    property string openEvent: "opened"
    property bool openingReported: false

    target: window

    function onVisibleChanged() {
        if (!window.visible) {
            openingReported = false
            window.SmoothUI.reportComponentClosed()
        }
    }

    function onFrameSwapped() {
        if (!openingReported && window.visible && interactionReady) {
            openingReported = true
            window.SmoothUI.reportComponentOpened(openEvent)
        }
    }
}
