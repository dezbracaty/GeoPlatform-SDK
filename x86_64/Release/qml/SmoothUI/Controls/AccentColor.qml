/*!
\qmltype AccentColor
\inqmlmodule SmoothUI.Controls
\brief Manages accent color shades with dark/light variants.

Provides a chain of accent color variations (normal → dark → darker → darkest
and light → lighter → lightest) following Fluent Design color ramp principles.
Each shade falls back to an opacity-based interpolation of the parent shade.
*/
import QtQuick
import SmoothUI.impl

Objects {
    id: control
    //! \brief Optional explicit interaction shades; null retains the existing opacity fallback.
    property var hoverLight: null
    property var pressedLight: null
    property var hoverDark: null
    property var pressedDark: null
    //! Optional light and dark gradient overrides. Each can supply normal,
    //! hovered and pressed stops, and a focus color.
    property var gradientLight: null
    property var gradientDark: null
    readonly property color gradientTextColor: "#092e31"
    //! \brief The base accent color value.
    required property var normal
    QtObject{
        id: d
        property var darkest
        property var darker
        property var dark
        property var light
        property var lighter
        property var lightest
    }
    //! \brief Gets or sets the darkest accent shade. Returns interpolated value if not explicitly set.
    function darkest(val){
        if(arguments.length === 0){
            if(d.darkest){
                return d.darkest
            }
            return Colors.withOpacity(control.darker(),0.7)
        }else{
            d.darkest = val
        }
    }
    //! \brief Gets or sets the darker accent shade. Returns interpolated value if not explicitly set.
    function darker(val){
        if(arguments.length === 0){
            if(d.darker){
                return d.darker
            }
            return Colors.withOpacity(control.dark(),0.8)
        }else{
            d.darker = val
        }
    }
    //! \brief Gets or sets the dark accent shade. Returns interpolated value if not explicitly set.
    function dark(val){
        if(arguments.length === 0){
            if(d.dark){
                return d.dark
            }
            return Colors.withOpacity(control.normal,0.9)
        }else{
            d.dark = val
        }
    }
    //! \brief Gets or sets the light accent shade. Returns interpolated value if not explicitly set.
    function light(val){
        if(arguments.length === 0){
            if(d.light){
                return d.light
            }
            return Colors.withOpacity(control.normal,0.9)
        }else{
            d.light = val
        }
    }
    //! \brief Gets or sets the lighter accent shade. Returns interpolated value if not explicitly set.
    function lighter(val){
        if(arguments.length === 0){
            if(d.lighter){
                return d.lighter
            }
            return Colors.withOpacity(control.light(),0.8)
        }else{
            d.lighter = val
        }
    }
    //! \brief Gets or sets the lightest accent shade. Returns interpolated value if not explicitly set.
    function lightest(val){
        if(arguments.length === 0){
            if(d.lightest){
                return d.lightest
            }
            return Colors.withOpacity(control.lighter(),0.7)
        }else{
            d.lightest = val
        }
    }
    //! \brief Returns the default accent brush for the given or current dark mode.
    function defaultBrushFor(isDark=null){
        if(isDark === null || isDark === undefined){
            isDark = Theme.dark
        }
        if(isDark){
            return lighter()
        }else{
            return dark()
        }
    }
    //! \brief Returns the hover brush, falling back to 80% opacity of the default brush.
    function secondaryBrushFor(isDark){
        if(isDark === null || isDark === undefined) isDark = Theme.dark
        const brush = isDark ? hoverDark : hoverLight
        return brush !== null && brush !== undefined ? brush : Colors.withOpacity(defaultBrushFor(isDark),0.8)
    }
    //! \brief Returns the pressed brush, falling back to 70% opacity of the default brush.
    function tertiaryBrushFor(isDark){
        if(isDark === null || isDark === undefined) isDark = Theme.dark
        const brush = isDark ? pressedDark : pressedLight
        return brush !== null && brush !== undefined ? brush : Colors.withOpacity(defaultBrushFor(isDark),0.7)
    }

    //! Returns the three opaque stops of an opt-in highlighted gradient.
    function gradientStopsFor(isDark, hovered, pressed) {
        const overrides = isDark ? gradientDark : gradientLight
        const stops = pressed ? overrides?.pressed : hovered ? overrides?.hovered : overrides?.normal
        if (stops)
            return stops

        // Keep the gradient light enough for its dark foreground.
        const lift = pressed ? 0.49 : hovered ? 0.62 : isDark ? 0.48 : 0.55
        const state = pressed ? tertiaryBrushFor(isDark)
                    : hovered ? secondaryBrushFor(isDark) : defaultBrushFor(isDark)
        const light = Qt.rgba(1, 1, 1, lift)
        return [
            Qt.tint(Qt.alpha(lighter(), 1), light),
            Qt.tint(Qt.alpha(normal, 1), light),
            Qt.tint(Qt.alpha(state, 1), light)
        ]
    }

    function gradientFocusFor(isDark) {
        const overrides = isDark ? gradientDark : gradientLight
        return overrides?.focus ?? Qt.tint(Qt.alpha(defaultBrushFor(isDark), 1),
                                         isDark ? "#59ffffff" : "#a60c2229")
    }

    function gradientSelectionTextFor(isDark) {
        const overrides = isDark ? gradientDark : gradientLight
        return overrides?.selectionText ?? gradientFocusFor(isDark)
    }

    function gradientSelectionSurfaceFor(isDark, baseColor) {
        const overrides = isDark ? gradientDark : gradientLight
        if (overrides?.selectionSurface)
            return overrides.selectionSurface
        const stops = gradientStopsFor(isDark, false, false)
        return [Qt.tint(baseColor, Qt.alpha(stops[0], 0.18)),
                Qt.tint(baseColor, Qt.alpha(stops[2], 0.10))]
    }
}
