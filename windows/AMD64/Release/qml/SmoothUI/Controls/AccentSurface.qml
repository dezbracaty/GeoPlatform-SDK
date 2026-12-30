import QtQuick

// Primary action background used by StandardButton.
Rectangle {
    id: surface

    required property bool dark
    required property AccentColor accentColor
    property bool hovered: false
    property bool pressed: false
    property bool focused: false
    readonly property var fill: accentColor.gradientStopsFor(dark, hovered, pressed)
    readonly property color focusColor: accentColor.gradientFocusFor(dark)

    radius: Theme.controlRadius
    bottomRightRadius: Math.max(2, radius - 3)
    border.width: 1
    border.color: Qt.tint(Theme.ofDark(dark).solidBackgroundFillColorSecondary,
                         Qt.alpha(focusColor, 0.50))
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: surface.fill[0] }
        GradientStop { position: 0.4; color: surface.fill[1] }
        GradientStop { position: 1; color: surface.fill[2] }
    }

    Rectangle {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 3
        anchors.rightMargin: 5
        width: Math.min(25, Math.round(parent.width / 4))
        height: 5
        topRightRadius: 5
        color: "#62ffffff"
        rotation: -7
    }

    Rectangle {
        anchors.fill: parent
        radius: surface.radius
        visible: surface.focused
        color: "transparent"
        border.width: 2
        border.color: surface.focusColor
        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: Math.max(0, surface.radius - 2)
            color: "transparent"
            border.width: 1
            border.color: surface.dark ? "#15282e" : "#ffffff"
        }
    }
}
