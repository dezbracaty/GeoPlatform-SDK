import QtQuick
import QtQuick.Templates as T
import SmoothUI.impl

/*!
    \qmltype StandardButton
    \inqmlmodule SmoothUI.Controls
    \brief The standard Fluent UI button with multiple appearance modes
*/

T.Button {
    id: control

    Component.onCompleted: control.clicked.connect(function() {
        control.SmoothUI.reportComponentEvent("clicked")
    })
    SmoothUI.theme: Theme.of(control)
    SmoothUI.iconFamily: FluentIcons.fontLoader.name
    //! \brief Whether the icon is mirrored in right-to-left layouts
    property bool iconMirrored: control.mirrored
    //! \brief The accent color for the button
    property var accentColor: SmoothUI.theme.accentColor
    //! \brief Whether to force the highlighted appearance
    property bool forceHighlighted: highlighted
    //! Selection in a group of views or options, independent of primary action emphasis.
    property bool optionSelected: false
    readonly property bool solidHighlight: forceHighlighted || optionSelected
    readonly property bool gradientSelection: background === standardBackground
        && Theme.gradientEnabledFor(control) && optionSelected && enabled
        && accentColor instanceof AccentColor
    // Only the standard background can guarantee that the accent text matches its fill.
    readonly property bool accentAppearance: background === standardBackground
        && Theme.gradientEnabledFor(control)
        && accentColor instanceof AccentColor
        && forceHighlighted && !optionSelected && !checkable && !checked && !autoExclusive && !flat
    readonly property bool behindModal: accentAppearance && Theme.isBehindModal(control)
    readonly property bool gradientPrimary: accentAppearance && enabled && !behindModal
    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)
    padding: Theme.controlPadding
    horizontalPadding: Theme.controlHorizontalPadding
    spacing: Theme.contentSpacing
    icon.width: 16
    icon.height: 16
    icon.color: control.SmoothUI.textColor
    focusPolicy: Qt.TabFocus
    font: Typography.body
    SmoothUI.textColor: {
        if (control.gradientSelection)
            return control.accentColor.gradientSelectionTextFor(control.SmoothUI.dark)
        if (control.accentAppearance && !control.behindModal)
            return control.enabled ? control.accentColor.gradientTextColor
                                   : control.SmoothUI.theme.res.textFillColorDisabled
        if(control.solidHighlight && !control.behindModal){
            if(!control.enabled){
                return control.SmoothUI.theme.res.textOnAccentFillColorDisabled
            }
            if(control.pressed){
                return control.SmoothUI.theme.res.textOnAccentFillColorSecondary
            }
            if(control.hovered){
                return control.SmoothUI.theme.res.textOnAccentFillColorPrimary
            }
            return control.SmoothUI.theme.res.textOnAccentFillColorPrimary
        }else{
            if(!control.enabled){
                return control.SmoothUI.theme.res.textFillColorDisabled
            }
            if(control.pressed){
                return control.SmoothUI.theme.res.textFillColorSecondary
            }
            if(control.flat && control.hovered){
                return control.SmoothUI.theme.res.textFillColorTertiary
            }
            return control.SmoothUI.theme.res.textFillColorPrimary
        }
    }
    contentItem: IconLabel {
        spacing: control.spacing
        mirrored: control.iconMirrored
        display: control.display
        icon: control.icon
        text: control.text
        font: control.font
        color: control.SmoothUI.textColor
        iconFamily: control.SmoothUI.iconFamily
        elideWidth: {
            var w = width - (leftPadding + rightPadding)
            if (display === T.AbstractButton.TextBesideIcon) {
                var hasIcon = icon.source.toString() !== "" || icon.name !== ""
                if (hasIcon) {
                    w -= (icon.width + spacing)
                }
            }
            return Math.ceil(w) + 1
        }
    }
    background: FocusItem{
        id: standardBackground
        implicitHeight: Theme.controlHeight
        implicitWidth: Theme.controlHeight
        radius: control.SmoothUI.radius
        target: control.gradientPrimary || control.gradientSelection || control.behindModal ? null : control
        ControlBackground {
            id: control_background
            anchors.fill: parent
            radius: control.SmoothUI.radius
            target: control
            highlighted: !control.accentAppearance && control.solidHighlight
            visible: !control.gradientPrimary && !control.gradientSelection
                && (!control.flat || control.down || control.checked || control.solidHighlight)
        }
        Loader {
            anchors.fill: parent
            active: control.gradientSelection
            sourceComponent: AccentDecoration {
                accentColor: control.accentColor
                SmoothUI.dark: control.SmoothUI.dark
                radius: control.SmoothUI.radius
                selected: true
                keyboardFocus: control.visualFocus
                indicatorWidth: 44
            }
        }
        Loader {
            anchors.fill: parent
            active: control.gradientPrimary
            sourceComponent: AccentSurface {
                accentColor: control.accentColor
                dark: control.SmoothUI.dark
                radius: control.SmoothUI.radius
                hovered: control.enabled && control.hovered
                pressed: control.pressed
                focused: control.visualFocus
            }
        }
    }
}
