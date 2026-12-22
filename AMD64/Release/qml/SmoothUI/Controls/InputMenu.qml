/*!
\qmltype InputMenu
\inqmlmodule SmoothUI.Controls
\brief A context menu for text editing operations.

Provides a themed right-click context menu with cut, copy, paste,
undo, and select all actions for text input controls.
*/
import QtQuick
import QtQuick.Controls
import SmoothUI.impl

Loader{
    id: control
    SmoothUI.theme: Theme.of(control)
    //! \brief Label for the Cut action.
    property string cutText : qsTr("Cut")
    //! \brief Label for the Copy action.
    property string copyText : qsTr("Copy")
    //! \brief Label for the Paste action.
    property string pasteText : qsTr("Paste")
    //! \brief Label for the Undo action.
    property string undoText : qsTr("Undo")
    //! \brief Label for the Select All action.
    property string selectAllText : qsTr("Select All")
    //! \brief Callback invoked when the Select All action is triggered.
    property var onClickSelectAll
    //! \brief The text input control this menu operates on.
    property var targetItem
    //! \brief Shows the context menu.
    function popup(){
        control.sourceComponent = comp_menu
    }
    width: 180
    Component{
        id: comp_menu
        Menu{
            id: popup
            width: control.width
            focus: false
            Component.onCompleted: {
                popup.popup()
            }
            SmoothUI.dark: control.SmoothUI.dark
            SmoothUI.primaryColor: control.SmoothUI.primaryColor
            onClosed:{
                control.sourceComponent = undefined
            }
            onVisibleChanged: {
                if(targetItem){
                    targetItem.forceActiveFocus()
                }
                if(visible && !item_clip.visible && !item_copy.visible && !item_paste.visible && !item_undo.visible && !item_select_all.visible){
                    visible = false
                    width = 0
                    clip = true
                }else{
                    width = control.width
                    clip = false
                }
            }
            Connections{
                target: {
                    if(targetItem){
                        return targetItem
                    }
                    return null
                }
                function onTextChanged() {
                    popup.close()
                }
                function onActiveFocusChanged() {
                    if(!targetItem.activeFocus){
                        popup.close()
                    }
                }
            }
            Item{
                id: item_clip
                height: visible ? 38 : 0
                visible: {
                    if(targetItem){
                        return targetItem.selectedText !== "" && !targetItem.readOnly
                    }
                    return false
                }
                ListTile{
                    anchors{
                        fill: parent
                        margins: 3
                    }
                    text:cutText
                    onClicked: {
                        targetItem.cut()
                        popup.close()
                    }
                    leading: Icon{
                        source: FluentIcons.graph_Cut
                        width: 16
                        height: 16
                    }
                    trailing: Label{
                        text: "Ctrl+X"
                        color: control.SmoothUI.theme.res.textFillColorTertiary
                    }
                }
            }
            Item{
                id: item_copy
                height: visible ? 38 : 0
                visible: {
                    if(targetItem){
                        return targetItem.selectedText !== ""
                    }
                    return false
                }
                ListTile{
                    anchors{
                        fill: parent
                        margins: 3
                    }
                    text: copyText
                    onClicked: {
                        targetItem.copy()
                        popup.close()
                    }
                    leading: Icon{
                        source: FluentIcons.graph_Copy
                        width: 16
                        height: 16
                    }
                    trailing: Label{
                        text: "Ctrl+C"
                        color: control.SmoothUI.theme.res.textFillColorTertiary
                    }
                }
            }
            Item{
                id: item_paste
                height: visible ? 38 : 0
                visible: targetItem.canPaste
                ListTile{
                    anchors{
                        fill: parent
                        margins: 3
                    }
                    text: pasteText
                    onClicked: {
                        targetItem.paste()
                        popup.close()
                    }
                    leading: Icon{
                        source: FluentIcons.graph_Paste
                        width: 16
                        height: 16
                    }
                    trailing: Label{
                        text: "Ctrl+V"
                        color: control.SmoothUI.theme.res.textFillColorTertiary
                    }
                }
            }
            Item{
                id: item_undo
                height: visible ? 38 : 0
                visible: targetItem.canUndo
                ListTile{
                    anchors{
                        fill: parent
                        margins: 3
                    }
                    text: undoText
                    onClicked: {
                        targetItem.undo()
                        popup.close()
                    }
                    leading: Icon{
                        source: FluentIcons.graph_Undo
                        width: 16
                        height: 16
                    }
                    trailing: Label{
                        text: "Ctrl+Z"
                        color: control.SmoothUI.theme.res.textFillColorTertiary
                    }
                }
            }
            Item{
                id: item_select_all
                height: visible ? 38 : 0
                visible: {
                    if(targetItem){
                        return targetItem.text !== ""
                    }
                    return false
                }
                ListTile{
                    anchors{
                        fill: parent
                        margins: 3
                    }
                    text: selectAllText
                    onClicked: {
                        if(control.onClickSelectAll){
                            control.onClickSelectAll()
                        }else{
                            targetItem.selectAll()
                        }
                        popup.close()
                    }
                    trailing: Label{
                        text: "Ctrl+A"
                        color: control.SmoothUI.theme.res.textFillColorTertiary
                    }
                }
            }
        }
    }
}
