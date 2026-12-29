import QtQuick as Quick
import SmoothUI.impl

Quick.ParallelAnimation {
    id: animation

    readonly property AnimationEventBinding eventBinding: AnimationEventBinding {}

    onRunningChanged: if (eventBinding) eventBinding.report(animation, running)
}
