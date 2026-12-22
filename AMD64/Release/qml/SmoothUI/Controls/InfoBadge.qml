/*!
\qmltype InfoBadge
\inqmlmodule SmoothUI.Controls
\brief A notification badge showing a count or dot indicator.

Provides a small badge that displays a numeric count with
overflow handling, or a simple dot indicator for notification
presence without count.
*/
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SmoothUI.impl

Item{
    id: control
    SmoothUI.theme: Theme.of(control)
    //! \brief Accent color for the badge background.
    property var accentColor: SmoothUI.theme.accentColor
    //! \brief Maximum count before showing overflow (e.g., "99+").
    property int overflowCount: 99
    //! \brief Whether to show a simple dot indicator instead of count.
    property bool dot: false
    //! \brief Size of the dot indicator when dot mode is enabled.
    property var dotSize: Qt.size(6,6)
    //! \brief Whether to display the badge when count is zero.
    property bool showZero: false
    //! \brief The numeric count displayed in the badge.
    property int count: 0
    //! \brief Background color of the badge.
    property color color: control.accentColor.defaultBrushFor(control.SmoothUI.dark)
    implicitHeight: dot ? rect_dot.height : label_count.height
    implicitWidth: dot ? rect_dot.width : label_count.width
    Label {
        id: label_count
        font: Typography.caption
        color: control.SmoothUI.theme.res.textFillColorInverse
        leftPadding: 2
        rightPadding: 2
        topPadding: 0
        bottomPadding: 0
        text: {
            if(control.count>overflowCount){
                return `${overflowCount}+`
            }
            return `${control.count}`
        }
        anchors.centerIn: parent
        visible: {
            if(control.dot){
                return false
            }
            if(control.count === 0 && !control.showZero){
                return false
            }
            return true
        }
        width: Math.max(implicitWidth,20)
        horizontalAlignment: Qt.AlignHCenter
        background: Rectangle{
            radius: control.height/2
            color: control.color
        }
    }
    Rectangle{
        id: rect_dot
        width: dotSize.width
        height: dotSize.height
        radius: height/2
        color: control.color
        visible: control.dot
    }
}
