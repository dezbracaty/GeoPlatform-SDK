import QtQuick
import QtQuick.Controls
import SmoothUI.Controls
import SmoothUI.impl

/*!
    \qmltype StatisticTimer
    \inqmlmodule SmoothUI.Controls
    \brief A countdown or count-up timer
*/

Statistic {
    id: control

    //! \brief The timer type, either Countdown or Countup
    //! \value StatisticTimerType.Countdown Counts down from the target date
    //! \value StatisticTimerType.Countup Counts up from the target date
    property int timerType: StatisticTimerType.Countdown
    //! \brief The target date for countdown/countup
    property date targetDate: new Date()
    //! \brief The time format string (e.g., "HH:mm:ss")
    property string format: "HH:mm:ss"
    //! \brief Emitted when a countdown reaches zero
    signal finished()
    //! \brief Emitted when the remaining time changes
    signal timeChanged(var remaining)

    formatter: function(v) {
        const diff = d.timeDiff
        if (isNaN(diff) || diff < 0) {
            if (diff < 0 && d.isCountdown && !d.finishedEmitted) {
                d.finishedEmitted = true
                control.finished()
                d.timer.stop()
            }
            return Tools.formatTimeStr(0, control.format)
        }
        return Tools.formatTimeStr(diff, control.format)
    }

    QtObject {
        id: d
        property bool isCountdown: control.timerType === StatisticTimerType.Countdown
        property real timeDiff: 0
        property bool finishedEmitted: false
    }

    Timer {
        id: d_timer
        interval: 16
        repeat: true
        running: control.visible
        onTriggered: {
            const now = Date.now()
            const target = control.targetDate.getTime()
            let diff
            if (d.isCountdown) {
                diff = target - now
            } else {
                diff = now - target
            }
            d.timeDiff = Math.max(diff, 0)
            control.timeChanged(d.timeDiff)
            if (d.isCountdown && diff <= 0 && !d.finishedEmitted) {
                d.finishedEmitted = true
                control.finished()
                d_timer.stop()
            }
        }
    }

    onTargetDateChanged: {
        d.finishedEmitted = false
        if (control.visible) {
            d_timer.start()
        }
    }

    onVisibleChanged: {
        if (control.visible) {
            d.finishedEmitted = false
            d_timer.start()
        } else {
            d_timer.stop()
        }
    }

    Component.onCompleted: {
        d_timer.start()
    }
}
