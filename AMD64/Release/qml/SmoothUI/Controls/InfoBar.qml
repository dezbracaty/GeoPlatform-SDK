/*!
\qmltype InfoBar
\inqmlmodule SmoothUI.Controls
\brief An informational banner with severity-based styling.

Displays status notifications with icon, title, message, optional
action, and close button. Supports Info, Success, Warning, and
Error severity levels with corresponding color schemes.
*/
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SmoothUI.impl

Item {
    id: control
    SmoothUI.theme: Theme.of(control)
    //! \brief Accent color for the info bar icon.
    property var accentColor: SmoothUI.theme.accentColor
    //! \brief Severity level of the notification.
    /// \value InfoBarType.Info Informational message
    /// \value InfoBarType.Warning Warning message
    /// \value InfoBarType.Error Error message
    /// \value InfoBarType.Success Success message
    property int severity: InfoBarType.Info
    //! \brief Title text of the info bar notification.
    property string title
    //! \brief Whether the close button is visible.
    property bool closable: true
    //! \brief Descriptive message text of the notification.
    property string message
    //! \brief Custom component replacing the default title.
    property Component titleItem
    //! \brief Custom component replacing the default message.
    property Component messageItem
    //! \brief Custom action component shown alongside the message.
    property Component action
    //! \brief Whether the severity icon is visible.
    property bool iconVisible: true
    //! \brief Callback invoked when the close button is clicked.
    property var onClickCloseListener: null
    //! \brief Maximum width of the message text before wrapping.
    property int messageMaximumWidth: 520
    //! \brief Top padding inside the info bar.
    property int topPadding: Theme.space12
    //! \brief Left padding inside the info bar.
    property int leftPadding: Theme.space12
    //! \brief Right padding inside the info bar.
    property int rightPadding: Theme.space12
    //! \brief Bottom padding inside the info bar.
    property int bottomPadding: Theme.space12
    Component{
        id: comp_title
        Label{
            font: Typography.bodyStrong
            text: control.title
        }
    }
    implicitWidth: item_content.width + leftPadding + rightPadding
    implicitHeight: item_content.height + topPadding + bottomPadding
    QtObject{
        id: d
        property bool isLong: Number(layout_message.width ) === control.messageMaximumWidth
    }
    Component{
        id: comp_message
        Item{
            implicitWidth: label_visible.implicitWidth
            implicitHeight: lbl_message.implicitHeight
            Label{
                id: label_visible
                font: Typography.body
                text: control.message
                wrapMode: Label.Wrap
                visible: false
            }
            Label{
                id: lbl_message
                width: maxWidth+10
                text: control.message
                wrapMode: Label.Wrap
            }
        }

    }
    Rectangle{
        radius: control.SmoothUI.radius
        anchors.fill: parent
        color: {
            if(severity === InfoBarType.Success){
                return control.SmoothUI.theme.res.systemFillColorSuccessBackground
            }else if(severity === InfoBarType.Error){
                return control.SmoothUI.theme.res.systemFillColorCriticalBackground
            }else if(severity === InfoBarType.Warning){
                return control.SmoothUI.theme.res.systemFillColorCautionBackground
            }
            return control.SmoothUI.theme.res.systemFillColorSolidAttentionBackground
        }
        border.width: 1
        border.color: control.SmoothUI.theme.res.cardStrokeColorDefault
    }
    Item{
        id: item_content
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
        x: control.leftPadding
        y: control.topPadding
        Icon{
            id: icon_info
            width: 20
            height: 20
            visible: control.iconVisible
            anchors{
                verticalCenter: btn_close.verticalCenter
            }
            color: {
                if(severity === InfoBarType.Success){
                    return control.SmoothUI.theme.res.systemFillColorSuccess
                }else if(severity === InfoBarType.Error){
                    return control.SmoothUI.theme.res.systemFillColorCritical
                }else if(severity === InfoBarType.Warning){
                    return control.SmoothUI.theme.res.systemFillColorCaution
                }
                return control.accentColor.defaultBrushFor(control.SmoothUI.dark)
            }
            source: {
                if(severity === InfoBarType.Success){
                    return FluentIcons.graph_CompletedSolid
                }else if(severity === InfoBarType.Error){
                    return FluentIcons.graph_StatusErrorFull
                }
                return FluentIcons.graph_InfoSolid
            }
        }
        AutoLoader{
            id: loader_title
            anchors{
                left: icon_info.right
                leftMargin: visible ? 14 : 0
                verticalCenter: btn_close.verticalCenter
            }
            visible: {
                if(!control.titleItem && control.title===""){
                    return false
                }
                return true
            }
            sourceComponent: {
                if(control.titleItem){
                    return titleItem
                }
                return comp_title
            }
        }
        Item{
            id: layout_message
            anchors{
                left: loader_title.right
                leftMargin: visible ? 14 : 0
                baseline: loader_title.baseline
            }
            width: Math.min(Math.min(loader_message.width,control.messageMaximumWidth),loader_message.width)
            height: loader_message.height
            visible: {
                if(!control.messageItem && control.message===""){
                    return false
                }
                return true
            }
            states: State {
                when: d.isLong
                AnchorChanges {
                    target: layout_message
                    anchors{
                        top: loader_title.bottom
                        left: loader_title.left
                        baseline: undefined
                    }
                }
                PropertyChanges {
                    target: layout_message
                    anchors.leftMargin: 0
                    anchors.topMargin: 6
                }
            }
            AutoLoader{
                id: loader_message
                property int maxWidth: layout_message.width
                sourceComponent: {
                    if(control.messageItem){
                        return control.messageItem
                    }
                    return comp_message
                }
            }
        }
        AutoLoader{
            id: loader_action
            anchors{
                left: layout_message.right
                leftMargin: visible ? 14 : 0
            }
            sourceComponent: control.action
            visible: control.action
            states: State {
                when: d.isLong
                AnchorChanges {
                    target: loader_action
                    anchors{
                        top: layout_message.bottom
                        left: layout_message.left
                    }
                }
                PropertyChanges {
                    target: loader_action
                    anchors.leftMargin: 0
                    anchors.topMargin: 14
                }
            }
        }
        IconButton{
            id: btn_close
            anchors{
                left: loader_action.right
                leftMargin: 14
            }
            icon.name: FluentIcons.graph_ChromeClose
            icon.width: 14
            icon.height: 14
            visible: control.closable
            states: State {
                when: d.isLong
                AnchorChanges {
                    target: btn_close
                    anchors{
                        left: layout_message.right
                    }
                }
                PropertyChanges {
                    target: btn_close
                    anchors.leftMargin: 0
                }
            }
            onClicked: {
                if(control.onClickCloseListener === null){
                    control.visible = false
                }else{
                    control.onClickCloseListener()
                }
            }
        }
    }
}
