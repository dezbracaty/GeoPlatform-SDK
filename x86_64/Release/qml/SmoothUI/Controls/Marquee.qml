/*!
\qmltype Marquee
\inqmlmodule SmoothUI.Controls
\brief A scrolling marquee text animation for overflowing content.

Animates items horizontally with a continuous scrolling effect
for displaying text or content that exceeds the available width.
*/
import QtQuick
import QtQuick.Controls
import SmoothUI.impl
import SmoothUI.Controls as SmoothAnimations

Item {
    id: control
    SmoothUI.theme: Theme.of(control)
    //! \brief Model providing items for the marquee.
    property var model
    //! \brief Speed multiplier for the scrolling animation (pixels per unit time).
    property int speedFactor: 30
    //! \brief Role name for accessing text from model items.
    property string textRole: "title"
    //! \brief Index of the currently displayed item in the model.
    property int currentIndex: 0
    //! \brief Delegate component for rendering each marquee item.
    property Component delegate: comp_label
    //! \brief Font used for the marquee text.
    property font font: Typography.subtitle
    //! \brief Layout direction for the scrolling animation.
    property int layoutDirection: Qt.LeftToRight
    implicitWidth: 400
    implicitHeight: 40
    clip: true
    Component{
        id: comp_label
        Label {
            font: control.font
            text: {
                var data = control.model[currentIndex]
                if(typeof data === "string"){
                    return data
                }
                return data[control.textRole]
            }
        }
    }
    HoverHandler{
        id: hover_handler
        onHoveredChanged: {
            if(hovered){
                anim_scroll.pause()
            }else{
                anim_scroll.resume()
            }
        }
    }
    Loader{
        id: loader_label
        property bool isLeftToRight: control.layoutDirection === Qt.LeftToRight
        property var modelData: control.model[control.currentIndex]
        property int index: control.currentIndex
        sourceComponent: control.delegate
        anchors.verticalCenter: parent.verticalCenter
        onLoaded: {
            anim_scroll.running = true
        }
    }
    SmoothAnimations.SequentialAnimation {
        id: anim_scroll
        PropertyAnimation {
            target: loader_label
            property: "x"
            from: loader_label.isLeftToRight ? -loader_label.width : control.width
            to: loader_label.isLeftToRight ? control.width : -loader_label.width
            duration: control.width * control.speedFactor
        }
        onFinished: {
            control.currentIndex = (control.currentIndex + 1) % model.length
            loader_label.sourceComponent = undefined
            loader_label.sourceComponent = control.delegate
        }
    }
}
