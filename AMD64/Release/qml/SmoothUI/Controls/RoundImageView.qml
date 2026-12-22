import QtQuick
import SmoothUI.impl

/*!
    \qmltype RoundImageView
    \inqmlmodule SmoothUI.Controls
    \brief An image view with rounded corners
*/

Item{
    id: control
    SmoothUI.theme: Theme.of(control)
    //! \brief The accent color used for the border.
    property var accentColor: SmoothUI.theme.accentColor
    //! \brief The corner radii as [topLeft, topRight, bottomRight, bottomLeft].
    property var radius: [round_clip.defalutRadius,round_clip.defalutRadius,round_clip.defalutRadius,round_clip.defalutRadius]
    //! \brief The image source URL.
    property url source
    //! \brief The source size of the image.
    property alias sourceSize: image.sourceSize
    //! \brief The width of the border in pixels.
    property int borderWidth : 0
    //! \brief The color of the border.
    property color borderColor: control.accentColor.defaultBrushFor(control.SmoothUI.dark)
    //! \brief The dash pattern for the border stroke.
    property var dashPattern: []
    //! \brief The style of the border line.
    property int borderStyle: Qt.SolidLine
    //! \brief The underlying Image item.
    property alias view: image
    RoundClip{
        id: round_clip
        property int defalutRadius: Math.min(control.width,control.height)/2
        anchors.fill: parent
        radius: control.radius
        Image {
            id: image
            anchors.fill: parent
            source: control.source
        }
        RoundRectangle{
            anchors.fill: parent
            color: Colors.transparent
            borderWidth: control.borderWidth
            radius: control.radius
            borderColor: control.borderColor
            dashPattern: control.dashPattern
            borderStyle: control.borderStyle
        }
    }
}
