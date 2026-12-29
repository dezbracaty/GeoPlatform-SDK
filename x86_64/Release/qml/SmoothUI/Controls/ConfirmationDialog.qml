/*!
    \qmltype ConfirmationDialog
    \inqmlmodule SmoothUI.Controls
    \brief A neutral modal confirmation with one current action for pointer and keyboard input.
*/
import QtQuick
import SmoothUI as S
import SmoothUI.Controls
import SmoothUI.impl

ContentDialog {
    id: control

    property string message
    required property string cancelText
    property string secondaryText
    required property string confirmText
    property bool cancelEnabled: true
    property bool secondaryEnabled: true
    property bool confirmEnabled: true
    property bool cancelVisible: true
    property bool secondaryVisible: secondaryText.length > 0
    property bool confirmVisible: true
    property int minimumActionWidth: 76
    property alias cancelObjectName: cancelButton.objectName
    property alias secondaryObjectName: secondaryButton.objectName
    property alias confirmObjectName: confirmButton.objectName
    signal cancelRequested()
    signal secondaryRequested()
    signal confirmRequested()

    accentHeading: false
    contentWidth: 300
    onOpened: {
        if (cancelButton.enabled && cancelButton.visible)
            cancelButton.forceActiveFocus(Qt.TabFocusReason)
    }

    function moveActionFocus(from, direction) {
        const actions = [cancelButton, secondaryButton, confirmButton]
        const start = actions.indexOf(from)
        for (let step = 1; step < actions.length; ++step) {
            const candidate = actions[(start + direction * step + actions.length) % actions.length]
            if (candidate.visible && candidate.enabled) {
                candidate.forceActiveFocus(Qt.TabFocusReason)
                return
            }
        }
    }

    contentItem: S.Label {
        wrapMode: Text.Wrap
        text: control.message
    }

    footer: S.DialogButtonBox {
        id: buttonBox
        SmoothUI.radius: control.SmoothUI.radius
        contentWidth: actionRow.implicitWidth
        contentItem: Row {
            id: actionRow
            spacing: buttonBox.spacing
        }

        Component.onCompleted: {
            // Qt Quick added defaultButton in 6.11.
            if ("defaultButton" in buttonBox) {
                buttonBox.defaultButton = cancelButton
                // Setting it after construction can append the existing button.
                if (buttonBox.itemAt(buttonBox.count - 1) === cancelButton)
                    buttonBox.moveItem(buttonBox.count - 1, 0)
            }
        }

        ActionButton {
            id: cancelButton
            objectName: control.objectName ? control.objectName + ".cancel" : ""
            text: control.cancelText
            visible: control.cancelVisible
            enabled: control.cancelEnabled
            onClicked: control.cancelRequested()
        }
        ActionButton {
            id: secondaryButton
            objectName: control.objectName ? control.objectName + ".secondary" : ""
            text: control.secondaryText
            visible: control.secondaryVisible
            enabled: control.secondaryEnabled
            onClicked: control.secondaryRequested()
        }
        ActionButton {
            id: confirmButton
            objectName: control.objectName ? control.objectName + ".confirm" : ""
            minimumWidth: Math.max(84, control.minimumActionWidth)
            text: control.confirmText
            visible: control.confirmVisible
            enabled: control.confirmEnabled
            onClicked: control.confirmRequested()
        }
    }

    component ActionButton: StandardButton {
        id: button
        property int minimumWidth: control.minimumActionWidth
        implicitWidth: Math.max(minimumWidth, implicitContentWidth + leftPadding + rightPadding)
        forceHighlighted: activeFocus && enabled && visible

        Keys.onPressed: function(event) {
            if (!control.opened || !button.activeFocus || !button.enabled || !button.visible)
                return
            if (event.key === Qt.Key_Space && event.isAutoRepeat) {
                event.accepted = true
            } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) {
                event.accepted = true
                control.moveActionFocus(button, event.key === Qt.Key_Left ? -1 : 1)
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                // On Windows, Qt 6.11 does not activate a focused button with Return or Enter.
                event.accepted = true
                if (!event.isAutoRepeat)
                    button.click()
            }
        }
        Keys.onReleased: function(event) {
            if (event.key === Qt.Key_Space && event.isAutoRepeat)
                event.accepted = true
        }

        HoverHandler {
            enabled: button.enabled && button.visible
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onHoveredChanged: {
                if (control.opened && hovered && point.pressedButtons === Qt.NoButton)
                    button.forceActiveFocus(Qt.MouseFocusReason)
            }
        }
    }
}
