/*!
\qmltype Acrylic
\inqmlmodule SmoothUI.Controls
\brief Creates an acrylic blur material effect similar to Windows Fluent Design.

Applies a gaussian blur to the content behind the control and overlays
a tinted, luminous layer with optional noise texture for the acrylic
visual effect.
*/
import QtQuick
import SmoothUI.impl

Item {
    id: control
    SmoothUI.theme: Theme.of(control)
    //! \brief The tint color applied over the blurred background.
    property color tintColor: Qt.rgba(1, 1, 1, 1)
    //! \brief Opacity of the tint overlay.
    property real tintOpacity: 0.65
    //! \brief Luminosity brightness added to the acrylic effect.
    property real luminosity: 0.01
    //! \brief Opacity of the noise texture overlay.
    property real noiseOpacity: 0.02
    //! \brief The source item to be blurred behind the acrylic.
    property alias target : effect_source.sourceItem
    //! \brief Radius of the gaussian blur effect.
    property int blurRadius: 32
    //! \brief Source rectangle area to capture for the blur effect.
    property rect targetRect: Qt.rect(control.x, control.y, control.width,control.height)
    ShaderEffectSource {
        id: effect_source
        anchors.fill: parent
        visible: false
        sourceRect: control.targetRect
    }
    FastBlur {
        id: fast_blur
        anchors.fill: parent
        source: effect_source
        radius: control.blurRadius
    }
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(1, 1, 1, luminosity)
    }
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(tintColor.r, tintColor.g, tintColor.b, tintOpacity)
    }
    Image {
        anchors.fill: parent
        source: "qrc:/qt/qml/SmoothUI/Controls/noise.webp"
        fillMode: Image.Tile
        opacity: control.noiseOpacity
    }
}
