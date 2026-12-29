/*!
\qmltype HighlightRectangle
\inqmlmodule SmoothUI.Controls
\brief A highlight overlay rectangle for selection indication.

Provides a themed accent-colored rectangle used for highlighting
selected items in lists and grids, with configurable orientation
and size.
*/
import QtQuick
import SmoothUI.impl
import SmoothUI.Controls as SmoothAnimations

Rectangle{
    id: control
    SmoothUI.theme: Theme.of(control)
    //! \brief Accent color brush for the highlight.
    property var accentColor: SmoothUI.theme.accentColor
    //! \brief Orientation of the highlight (vertical selection bar).
    property int orientation: Qt.Vertical
    //! \brief Size of the highlight in the orientation direction.
    property int highlightSize: 18
    //! \brief Whether the highlight is active/visible.
    property bool highlight
    //! \brief Start offset of the highlight bar.
    property int startOffset: d.offset
    //! \brief End offset of the highlight bar.
    property int endOffset: d.offset
    //! \brief The target list/view for tracking selection changes.
    property var target
    //! \brief Left margin for the highlight positioning.
    property int leftMargin : 0
    //! \brief Bottom margin for the highlight positioning.
    property int bottomMargin : 0
    height: d.vertical ? 0 : 3
    width: d.vertical ? 3 : 0
    radius: 1.5
    color: control.accentColor.defaultBrushFor(control.SmoothUI.dark)
    visible: {
        if(trans_enter.running || trans_start_pop.running || trans_end_pop.running){
            return true
        }
        return highlight
    }
    anchors{
        left: d.vertical ? parent.left : parent.left
        leftMargin: d.vertical ? control.leftMargin : control.startOffset
        top: d.vertical ? parent.top : undefined
        bottom: d.vertical ? parent.bottom : parent.bottom
        topMargin: d.vertical ? control.startOffset : undefined
        bottomMargin: d.vertical ? control.endOffset : control.bottomMargin
        right: d.vertical ? undefined : parent.right
        rightMargin: d.vertical ? 0 : control.endOffset
    }
    state: "normal"
    QtObject{
        id: d
        property bool vertical: control.orientation === Qt.Vertical
        property int offset: vertical ? (control.parent.height - control.highlightSize)/2 : (control.parent.width - control.highlightSize)/2
        onOffsetChanged: {
            control.state = "pop"
        }
    }
    onHighlightChanged: {
        if(highlight){
            var offset = target.currentIndex-target.enterLastIndex
            if(offset>0 && !trans_enter.running){
                control.state = "startEnter"
                control.state = "normal"
            }
            if(offset<0 && !trans_enter.running){
                control.state = "endEnter"
                control.state = "normal"
            }
            target.enterLastIndex = target.currentIndex
        }else{
            offset = target.currentIndex-target.popLastIndex
            if(offset>0 && !trans_enter.running && !trans_end_pop.running){
                control.state = "pop"
                control.state = "endPop"
            }
            if(offset<0 && !trans_enter.running && !trans_start_pop.running){
                control.state = "pop"
                control.state = "startPop"
            }
            target.popLastIndex = target.currentIndex
        }
    }
    states: [
        State{
            name:"endEnter"
            PropertyChanges {
                target: control
                endOffset: 0
                startOffset: d.offset
            }
        },
        State{
            name:"startEnter"
            PropertyChanges {
                target: control
                endOffset: d.offset
                startOffset: 0
            }
        },
        State{
            name:"normal"
            PropertyChanges {
                target: control
                endOffset: d.offset
                startOffset: d.offset
            }
        },
        State{
            name:"endPop"
            PropertyChanges {
                target: control
                endOffset: 0
                startOffset: d.offset
            }
        },
        State{
            name:"startPop"
            PropertyChanges {
                target: control
                endOffset: d.offset
                startOffset: 0
            }
        },
        State{
            name:"pop"
            PropertyChanges {
                target: control
                endOffset: d.offset
                startOffset: d.offset
            }
        }
    ]
    transitions: [
        SmoothAnimations.Transition{
            id: trans_enter
            to: "normal"
            SequentialAnimation{
                PauseAnimation {
                    duration: Theme.fastAnimationDuration
                }
                PropertyAnimation {
                    target: control
                    properties: "startOffset,endOffset"
                    duration: Theme.fastAnimationDuration
                    easing.type: Theme.animationCurve
                }
            }
        },
        SmoothAnimations.Transition{
            id: trans_end_pop
            to: "endPop"
            onRunningChanged: {
                if(!running){
                    control.endOffset =  d.offset
                    control.startOffset = d.offset
                }
            }
            SequentialAnimation{
                PropertyAnimation {
                    target: control
                    properties: "startOffset,endOffset"
                    duration: Theme.fastAnimationDuration
                    easing.type: Theme.animationCurve
                }
            }
        },
        SmoothAnimations.Transition{
            id: trans_start_pop
            to: "startPop"
            onRunningChanged: {
                if(!running){
                    control.endOffset =  d.offset
                    control.startOffset = d.offset
                }
            }
            SequentialAnimation{
                PropertyAnimation {
                    target: control
                    properties: "startOffset,endOffset"
                    duration: Theme.fastAnimationDuration
                    easing.type: Theme.animationCurve
                }
            }
        }
    ]
}
