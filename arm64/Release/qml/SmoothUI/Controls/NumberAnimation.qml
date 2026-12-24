import QtQuick as Quick
import SmoothUI.impl

Quick.NumberAnimation {
    id: animation

    readonly property AnimationEventBinding eventBinding: AnimationEventBinding {}

    onRunningChanged: if (eventBinding) eventBinding.report(animation, running)
}
