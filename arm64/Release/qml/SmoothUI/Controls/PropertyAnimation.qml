import QtQuick as Quick
import SmoothUI.impl

Quick.PropertyAnimation {
    id: animation

    readonly property AnimationEventBinding eventBinding: AnimationEventBinding {}

    onRunningChanged: if (eventBinding) eventBinding.report(animation, running)
}
