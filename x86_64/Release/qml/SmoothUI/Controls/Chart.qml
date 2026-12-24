/*!
\qmltype Chart
\inqmlmodule SmoothUI.Controls
\brief A charting component supporting multiple chart types.

Provides data visualization on a \l Canvas using the integrated
Chart.js rendering engine. Supports animations, configurable
options, and dynamic data updates.
*/
import QtQuick
import QtQuick.Controls
import "Chart.js" as Chart
import SmoothUI.Controls as SmoothAnimations

Canvas {
    id: control
    //! \brief Chart type (e.g., "line", "bar", "pie", "doughnut").
    property string type
    //! \brief Chart data sets and labels for rendering.
    property var datas
    //! \brief Chart.js configuration options.
    property var options
    //! \brief Animation progress value from 0 to 1.
    property double chartAnimationProgress: 0.1
    //! \brief Easing curve used for chart animation.
    property int animationEasingType: Theme.animationCurve
    //! \brief Duration of the chart animation in milliseconds.
    property double animationDuration: Theme.slowAnimationDuration
    //! \brief Whether the chart animation is currently running.
    property alias animationRunning: anim_chart.running
    //! \brief Emitted when the chart animation completes.
    signal animationFinished()
    //! \brief Triggers a transition animation to display new data.
    function animateToNewData()
    {
        chartAnimationProgress = 0.1
        d.jsChart.update()
        anim_chart.restart()
    }
    QtObject{
        id: d
        property var jsChart: undefined
        property var cachedContext
        property var cachedData
        property var cachedOptions
    }
    MouseArea {
        id: event
        anchors.fill: parent
        hoverEnabled: true
        enabled: true
        property var handler: undefined
        property QtObject mouseEvent: QtObject {
            property int left: 0
            property int top: 0
            property int x: 0
            property int y: 0
            property int clientX: 0
            property int clientY: 0
            property string type: ""
            property var target
        }
        function submitEvent(mouse, type) {
            mouseEvent.type = type
            mouseEvent.clientX = mouse ? mouse.x : 0
            mouseEvent.clientY = mouse ? mouse.y : 0
            mouseEvent.x = mouse ? mouse.x : 0
            mouseEvent.y = mouse ? mouse.y : 0
            mouseEvent.left = 0
            mouseEvent.top = 0
            mouseEvent.target = control
            if(handler) {
                handler(mouseEvent)
            }
            control.requestPaint()
        }
        onClicked:
            (mouse)=> {
                submitEvent(mouse, "click")
            }
        onPositionChanged:
            (mouse)=> {
                submitEvent(mouse, "mousemove")
            }
        onExited: {
            submitEvent(undefined, "mouseout")
        }
        onEntered: {
            submitEvent(undefined, "mouseenter")
        }
        onPressed:
            (mouse)=> {
                submitEvent(mouse, "mousedown")
            }
        onReleased:
            (mouse)=> {
                submitEvent(mouse, "mouseup")
            }
    }
    SmoothAnimations.PropertyAnimation {
        id: anim_chart
        target: control
        property: "chartAnimationProgress"
        alwaysRunToEnd: true
        to: 1
        duration: control.animationDuration
        easing.type: control.animationEasingType
        onFinished: {
            control.animationFinished()
        }
    }
    onChartAnimationProgressChanged: {
        control.requestPaint()
    }
    onPaint: {
        if(control.getContext('2d') !== null && d.cachedContext !== control.getContext('2d') || d.cachedData !== control.datas || d.cachedOptions !== control.options) {
            var ctx = control.getContext('2d')
            d.jsChart =  Chart.build(ctx, {type: control.type,data: control.datas,options: control.options})
            d.cachedData = control.datas
            d.cachedContext = control.getContext('2d')
            d.cachedOptions = control.options
            d.jsChart.bindEvents(function(newHandler) {event.handler = newHandler})
            anim_chart.start()
        }
        d.jsChart.draw(chartAnimationProgress)
    }
    onWidthChanged: {
        if(d.jsChart) {
            d.jsChart.resize()
        }
    }
    onHeightChanged: {
        if(d.jsChart) {
            d.jsChart.resize()
        }
    }
}
