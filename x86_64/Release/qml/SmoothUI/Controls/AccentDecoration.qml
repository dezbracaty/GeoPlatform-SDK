import QtQuick
import SmoothUI.impl

/*!
    \qmltype AccentDecoration
    \inqmlmodule SmoothUI.Controls
    \brief The light accent surface and short indicator of a heading or selection.

    The caller supplies its original rectangle color, geometry and selection.
    The original surface remains visible when accent gradients are disabled.
*/
Rectangle {
    id: decoration
    enum Role { Selection, Heading, UnderlinedTab, CompactSelection }

    property int role: AccentDecoration.Selection
    property bool decorationEnabled: true
    property bool selected: false
    property bool hovered: false
    property bool keyboardFocus: false
    property bool dividerVisible: false
    property bool leading: role === AccentDecoration.Heading
    property real indicatorWidth: 28
    // Optional x and width in local coordinates. A negative width keeps the default positioning.
    property rect indicatorBounds: Qt.rect(0, 0, -1, 0)
    property AccentColor accentColor: SmoothUI.theme.accentColor
    property color selectedFill: role === AccentDecoration.CompactSelection
        ? Qt.alpha(accentColor.defaultBrushFor(SmoothUI.dark), 0.09)
        : role === AccentDecoration.UnderlinedTab ? SmoothUI.theme.res.cardBackgroundColor
                                                  : SmoothUI.theme.res.subtleFillColorSecondary
    property color normalForeground: SmoothUI.theme.res.textFillColorPrimary
    property color normalIconForeground: normalForeground
    property color solidSelectedForeground: accentColor.defaultBrushFor(SmoothUI.dark)
    property color dividerColor: SmoothUI.theme.res.dividerStrokeColorDefault
    readonly property bool emphasized: decorationEnabled && Theme.gradientEnabledFor(decoration)
        && (role === AccentDecoration.Heading || selected)
    readonly property color selectedTextColor: accentColor.gradientSelectionTextFor(SmoothUI.dark)
    readonly property color foreground: selected
        ? (emphasized ? selectedTextColor : solidSelectedForeground) : normalForeground
    readonly property color iconForeground: emphasized && selected
        ? selectedTextColor : normalIconForeground
    readonly property var selectionFill: emphasized ? accentColor.gradientSelectionSurfaceFor(
        SmoothUI.dark, SmoothUI.theme.res.solidBackgroundFillColorSecondary) : []
    readonly property var route: emphasized ? accentColor.gradientStopsFor(SmoothUI.dark, false, false) : []

    SmoothUI.theme: Theme.of(decoration)
    color: role === AccentDecoration.Heading ? SmoothUI.theme.res.solidBackgroundFillColorSecondary
        : selected ? selectedFill
        : hovered ? SmoothUI.theme.res.subtleFillColorSecondary : "transparent"
    border.width: emphasized && role !== AccentDecoration.Heading ? Theme.borderWidth : 0
    border.color: Qt.tint(SmoothUI.theme.res.solidBackgroundFillColorSecondary,
                         Qt.alpha(accentColor.gradientFocusFor(SmoothUI.dark), 0.25))
    gradient: emphasized ? treatment : null
    Gradient {
        id: treatment
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: decoration.selectionFill[0] ?? "transparent" }
        GradientStop { position: 1; color: decoration.selectionFill[1] ?? "transparent" }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Theme.borderWidth
        visible: decoration.dividerVisible && !decoration.emphasized
        color: decoration.dividerColor
    }

    Rectangle {
        readonly property bool customBounds: decoration.indicatorBounds.width >= 0
        visible: decoration.emphasized || (decoration.selected
            && decoration.role === AccentDecoration.UnderlinedTab)
        x: customBounds ? Math.max(0, Math.min(decoration.indicatorBounds.x, parent.width))
                        : decoration.leading ? Math.min(13, parent.width / 6) : (parent.width - width) / 2
        anchors.bottom: parent.bottom
        anchors.bottomMargin: decoration.role === AccentDecoration.Heading ? 0 : 2
        width: customBounds ? Math.min(decoration.indicatorBounds.width, parent.width - x)
                            : Math.min(decoration.emphasized ? decoration.indicatorWidth : 28, parent.width * 0.68)
        height: decoration.role === AccentDecoration.Heading || !decoration.emphasized ? 2 : 3
        radius: 1
        topRightRadius: 0
        color: decoration.accentColor.defaultBrushFor(decoration.SmoothUI.dark)
        gradient: decoration.emphasized ? trackGradient : null
        Gradient {
            id: trackGradient
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: decoration.route[0] ?? "transparent" }
            GradientStop { position: 0.49; color: decoration.route[1] ?? "transparent" }
            GradientStop { position: 1; color: decoration.route[2] ?? "transparent" }
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: decoration.keyboardFocus
        radius: decoration.radius
        color: "transparent"
        border.width: Theme.focusBorderWidth
        border.color: decoration.emphasized
            ? decoration.accentColor.gradientFocusFor(decoration.SmoothUI.dark)
            : decoration.accentColor.defaultBrushFor(decoration.SmoothUI.dark)
    }
}
