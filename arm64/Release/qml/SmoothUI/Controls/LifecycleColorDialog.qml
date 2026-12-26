import QtQuick
import QtQuick.Dialogs as QtDialogs
import SmoothUI.impl

QtDialogs.ColorDialog {
    id: control

    function reportOpened() {
        if (visible)
            control.SmoothUI.reportDialogOpened(parentWindow)
    }

    onVisibleChanged: {
        if (visible)
            Qt.callLater(reportOpened)
        else
            control.SmoothUI.reportComponentClosed()
    }
}
