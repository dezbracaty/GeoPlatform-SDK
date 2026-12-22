import QtQuick as Quick
import SmoothUI.impl

Quick.RotationAnimator {
    id: animation

    readonly property AnimationEventBinding eventBinding: AnimationEventBinding {}

    onRunningChanged: if (eventBinding) eventBinding.report(animation, running)
}
