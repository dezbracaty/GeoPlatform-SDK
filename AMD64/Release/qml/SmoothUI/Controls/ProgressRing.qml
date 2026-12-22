/*!
\qmltype ProgressRing
\inqmlmodule SmoothUI.Controls
\brief A circular progress indicator.

Provides a circular/ring progress indicator based on ProgressBar
with configurable stroke width, animation duration, and
accent/background colors.
*/
import QtQuick
import QtQuick.Controls
import SmoothUI.impl
import SmoothUI.Controls as SmoothAnimations

ProgressBar{
    id: control
    SmoothUI.theme: Theme.of(control)
    //! \brief Accent color brush for the progress ring.
    property var accentColor: SmoothUI.theme.accentColor
    //! \brief Width of the progress ring stroke in pixels.
    property real strokeWidth: 6
    //! \brief Duration of the indeterminate animation in milliseconds.
    property int duration: 2000
    //! \brief Background color of the progress ring track.
    property color backgroundColor: control.SmoothUI.theme.res.inactiveBackgroundColor
    //! \brief Active accent color brush for the progress ring.
    property color activeColor: accentColor.defaultBrushFor(control.SmoothUI.dark)
    indeterminate : false
    clip: true
    background: Rectangle {
        implicitWidth: 56
        implicitHeight: 56
        radius: control.width/2
        color:"transparent"
        border.color: control.backgroundColor
        border.width: control.strokeWidth
    }
    onIndeterminateChanged:{
        canvas.requestPaint()
    }
    QtObject{
        id: d
        property real _radius: control.width/2-control.strokeWidth/2
        property real _progress: control.indeterminate ? 0.0 :  control.visualPosition
        on_ProgressChanged: {
            canvas.requestPaint()
        }
    }
    Connections{
        target: Theme
        function onDarkChanged(){
            canvas.requestPaint()
        }
    }
    contentItem: Item {
        id: layout_item
        Canvas {
            id: canvas
            anchors.fill: parent
            antialiasing: true
            renderTarget: Canvas.Image
            property real startAngle: 0
            property real sweepAngle: 0
            property color strokeColor: control.activeColor
            onStrokeColorChanged:{
                canvas.requestPaint()
            }
            SmoothAnimations.SequentialAnimation on startAngle {
                loops: Animation.Infinite
                running: control.visible && control.indeterminate
                PropertyAnimation { from: 0; to: 450; duration: control.duration/2 }
                PropertyAnimation { from: 450; to: 1080; duration: control.duration/2 }
            }
            SmoothAnimations.SequentialAnimation on sweepAngle {
                loops: Animation.Infinite
                running: control.visible && control.indeterminate
                PropertyAnimation { from: 0; to: 180; duration: control.duration/2 }
                PropertyAnimation { from: 180; to: 0; duration: control.duration/2 }
            }
            onStartAngleChanged: {
                requestPaint()
            }
            onPaint: {
                var ctx = canvas.getContext("2d")
                ctx.clearRect(0, 0, canvas.width, canvas.height)
                ctx.save()
                ctx.lineWidth = control.strokeWidth
                ctx.strokeStyle = canvas.strokeColor
                ctx.lineCap = "round"
                ctx.beginPath()
                if(control.indeterminate){
                    ctx.arc(width/2, height/2, d._radius , Math.PI * (startAngle - 90) / 180,  Math.PI * (startAngle - 90 + sweepAngle) / 180)
                }else{
                    ctx.arc(width/2, height/2, d._radius , -0.5 * Math.PI , -0.5 * Math.PI + d._progress * 2 * Math.PI)
                }
                ctx.stroke()
                ctx.closePath()
                ctx.restore()
            }
        }
    }
}
