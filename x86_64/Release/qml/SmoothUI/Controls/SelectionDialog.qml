/*!
    \qmltype SelectionDialog
    \inqmlmodule SmoothUI.Controls
    \brief A modal single-selection list with an explicit confirmation step.
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SmoothUI as S
import SmoothUI.Controls
import SmoothUI.impl

ContentDialog {
    id: control

    // Options have a unique, nonempty string value, a label and an optional description.
    required property var options
    property Component details
    property string confirmText: qsTr("Confirm")
    property string cancelText: qsTr("Cancel")
    signal selectionAccepted(string value)
    signal selectionCanceled()

    width: parent ? Math.min(560, parent.width - 2 * Theme.dialogPadding) : 560
    focus: true
    closePolicy: Popup.CloseOnEscape

    QtObject {
        id: selectionState
        property string choice: ""
        property bool submitted: false
        readonly property bool canConfirm: choice.length > 0
            && control.options.some(option => option.value === choice)
    }

    onAboutToShow: {
        selectionState.choice = ""
        selectionState.submitted = false
        scroll.viewport.contentY = 0
    }
    onOpened: {
        const first = rows.itemAt(0) || cancelButton
        first.forceActiveFocus(Qt.TabFocusReason)
    }
    onClosed: {
        selectionState.choice = ""
        if (!selectionState.submitted)
            selectionCanceled()
    }

    function submit() {
        if (!opened || selectionState.submitted || !selectionState.canConfirm)
            return
        selectionState.submitted = true
        const value = selectionState.choice
        close()
        selectionAccepted(value)
    }

    contentItem: ScrollView {
        id: scroll
        readonly property Flickable viewport: contentItem as Flickable
        contentWidth: availableWidth
        contentHeight: entries.implicitHeight
        implicitHeight: Math.min(entries.implicitHeight, 480,
                                 Math.max(0, (control.parent ? control.parent.height : 640)
                                          - control.implicitHeaderHeight - control.implicitFooterHeight
                                          - 4 * Theme.dialogPadding))
        clip: true
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        ColumnLayout {
            id: entries
            width: scroll.availableWidth
            spacing: Theme.space8

            Loader {
                Layout.fillWidth: true
                visible: item !== null
                sourceComponent: control.details
            }

            Repeater {
                id: rows
                model: control.options

                ListTile {
                    id: row
                    required property var modelData
                    required property int index

                    objectName: control.objectName ? control.objectName + ".option." + modelData.value : ""
                    Layout.fillWidth: true
                    topPadding: Theme.space8
                    bottomPadding: Theme.space8
                    text: modelData.label
                    highlighted: selectionState.choice === modelData.value
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: text
                    Accessible.description: modelData.description || ""
                    Accessible.checkable: true
                    Accessible.checked: highlighted
                    Accessible.onPressAction: choose()

                    function choose() { selectionState.choice = modelData.value }

                    onClicked: {
                        forceActiveFocus(Qt.MouseFocusReason)
                        choose()
                    }
                    Keys.onReturnPressed: choose()
                    Keys.onEnterPressed: choose()
                    Keys.onUpPressed: rows.itemAt(index - 1)?.forceActiveFocus(Qt.TabFocusReason)
                    Keys.onDownPressed: rows.itemAt(index + 1)?.forceActiveFocus(Qt.TabFocusReason)
                    onActiveFocusChanged: {
                        if (!activeFocus)
                            return
                        const viewport = scroll.viewport
                        if (y < viewport.contentY)
                            viewport.contentY = y
                        else if (y + height > viewport.contentY + scroll.availableHeight)
                            viewport.contentY = y + height - scroll.availableHeight
                    }

                    background: FocusItem {
                        target: row
                        radius: row.radius
                        implicitWidth: 100
                        implicitHeight: Theme.controlHeight

                        AccentDecoration {
                            anchors.fill: parent
                            radius: row.radius
                            selected: row.highlighted
                            selectedFill: Qt.alpha(solidSelectedForeground, 0.20)
                            color: selected ? selectedFill
                                            : Theme.uncheckedInputColor(row, true, true, row.SmoothUI.dark)
                        }
                    }

                    leading: S.RadioButton {
                        text: ""
                        padding: 0
                        focusPolicy: Qt.NoFocus
                        Accessible.ignored: true
                        checkable: false
                        checked: row.highlighted
                        onClicked: row.clicked()
                    }
                    container: ColumnLayout {
                        spacing: Theme.space4
                        S.Label {
                            Layout.fillWidth: true
                            text: row.text
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                            font: row.highlighted ? Typography.bodyStrong : Typography.body
                        }
                        S.Label {
                            Layout.fillWidth: true
                            visible: text.length > 0
                            text: row.modelData.description || ""
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                            color: Theme.of(control).res.textFillColorSecondary
                        }
                    }
                }
            }
        }
    }

    footer: S.DialogButtonBox {
        StandardButton {
            id: cancelButton
            objectName: control.objectName ? control.objectName + ".cancel" : ""
            text: control.cancelText
            onClicked: control.close()
            Keys.onReturnPressed: control.close()
            Keys.onEnterPressed: control.close()
        }
        StandardButton {
            objectName: control.objectName ? control.objectName + ".confirm" : ""
            text: control.confirmText
            enabled: control.opened && selectionState.canConfirm && !selectionState.submitted
            forceHighlighted: true
            onClicked: control.submit()
            Keys.onReturnPressed: control.submit()
            Keys.onEnterPressed: control.submit()
        }
    }
}
