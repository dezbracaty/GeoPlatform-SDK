/*!
\qmltype FastBlur
\inqmlmodule SmoothUI.Controls
\brief A GPU-accelerated gaussian blur effect.

Applies a fast gaussian blur to a source item using
ShaderEffect with configurable blur radius.
*/
import QtQuick
import SmoothUI.impl

Item {
    id: control
    implicitWidth: source ? source.width : 100
    implicitHeight: source ? source.height : 100
    SmoothUI.theme: Theme.of(control)
    //! \brief The source item to blur.
    property variant source
    //! \brief The blur radius. Higher values produce stronger blur.
    property real radius: 0.0
    //! \brief Whether to preserve edge pixels when blurring.
    property bool transparentBorder: false
    //! \brief Whether to cache the blurred result in a ShaderEffectSource.
    property bool cached: false
    ShaderEffectSource {
        id: itm_cache
        anchors.fill: shader_effect
        visible: control.cached
        sourceItem: shader_effect
        live: true
        hideSource: visible
        smooth: control.radius > 0
    }
    property string __internalBlurVertexShader: "qrc:/qt/qml/SmoothUI/Controls/shaders/fastblur_internal.vert.qsb"
    property string __internalBlurFragmentShader: "qrc:/qt/qml/SmoothUI/Controls/shaders/fastblur_internal.frag.qsb"
    ShaderEffect {
        id: level0
        property variant source: control.source
        anchors.fill: parent
        visible: false
        smooth: true
    }
    ShaderEffectSource {
        id: level1
        width: Math.ceil(shader_effect.width / 32) * 32
        height: Math.ceil(shader_effect.height / 32) * 32
        sourceItem: level0
        hideSource: control.visible
        sourceRect: transparentBorder ? Qt.rect(-64, -64, shader_effect.width, shader_effect.height) : Qt.rect(0, 0, 0, 0)
        visible: false
        smooth: control.radius > 0
    }
    ShaderEffect {
        id: effect1
        property variant source: level1
        property real yStep: 1/height
        property real xStep: 1/width
        anchors.fill: level2
        visible: false
        smooth: true
        vertexShader: __internalBlurVertexShader
        fragmentShader: __internalBlurFragmentShader
    }
    ShaderEffectSource {
        id: level2
        width: level1.width / 2
        height: level1.height / 2
        sourceItem: effect1
        hideSource: control.visible
        visible: false
        smooth: true
    }
    ShaderEffect {
        id: effect2
        property variant source: level2
        property real yStep: 1/height
        property real xStep: 1/width
        anchors.fill: level3
        visible: false
        smooth: true
        vertexShader: __internalBlurVertexShader
        fragmentShader: __internalBlurFragmentShader
    }
    ShaderEffectSource {
        id: level3
        width: level2.width / 2
        height: level2.height / 2
        sourceItem: effect2
        hideSource: control.visible
        visible: false
        smooth: true
    }
    ShaderEffect {
        id: effect3
        property variant source: level3
        property real yStep: 1/height
        property real xStep: 1/width
        anchors.fill: level4
        visible: false
        smooth: true
        vertexShader: __internalBlurVertexShader
        fragmentShader: __internalBlurFragmentShader
    }
    ShaderEffectSource {
        id: level4
        width: level3.width / 2
        height: level3.height / 2
        sourceItem: effect3
        hideSource: control.visible
        visible: false
        smooth: true
    }
    ShaderEffect {
        id: effect4
        property variant source: level4
        property real yStep: 1/height
        property real xStep: 1/width
        anchors.fill: level5
        visible: false
        smooth: true
        vertexShader: __internalBlurVertexShader
        fragmentShader: __internalBlurFragmentShader
    }
    ShaderEffectSource {
        id: level5
        width: level4.width / 2
        height: level4.height / 2
        sourceItem: effect4
        hideSource: control.visible
        visible: false
        smooth: true
    }
    ShaderEffect {
        id: effect5
        property variant source: level5
        property real yStep: 1/height
        property real xStep: 1/width
        anchors.fill: level6
        visible: false
        smooth: true
        vertexShader: __internalBlurVertexShader
        fragmentShader: __internalBlurFragmentShader
    }
    ShaderEffectSource {
        id: level6
        width: level5.width / 2
        height: level5.height / 2
        sourceItem: effect5
        hideSource: control.visible
        visible: false
        smooth: true
    }
    Item {
        id: dummysource
        width: 1
        height: 1
        visible: false
    }
    ShaderEffectSource {
        id: dummy
        width: 1
        height: 1
        sourceItem: dummysource
        visible: false
        smooth: false
        live: false
    }
    ShaderEffect {
        id: shader_effect
        property variant source1: level1
        property variant source2: level2
        property variant source3: level3
        property variant source4: level4
        property variant source5: level5
        property variant source6: level6
        property real lod: Math.sqrt(control.radius / 64.0) * 1.2 - 0.2
        property real weight1
        property real weight2
        property real weight3
        property real weight4
        property real weight5
        property real weight6
        x: transparentBorder ? -64 : 0
        y: transparentBorder ? -64 : 0
        width: transparentBorder ? parent.width + 128 : parent.width
        height: transparentBorder ? parent.height + 128 : parent.height
        function weight(v) {
            if (v <= 0.0)
                return 1.0
            if (v >= 0.5)
                return 0.0

            return 1.0 - v * 2.0
        }
        function calculateWeights() {
            const w1 = weight(Math.abs(lod - 0.100))
            const w2 = weight(Math.abs(lod - 0.300))
            const w3 = weight(Math.abs(lod - 0.500))
            const w4 = weight(Math.abs(lod - 0.700))
            const w5 = weight(Math.abs(lod - 0.900))
            const w6 = weight(Math.abs(lod - 1.100))
            const sum = w1 + w2 + w3 + w4 + w5 + w6
            weight1 = w1 / sum
            weight2 = w2 / sum
            weight3 = w3 / sum
            weight4 = w4 / sum
            weight5 = w5 / sum
            weight6 = w6 / sum
            upateSources()
        }
        function upateSources() {
            const sources = new Array()
            const weights = new Array()
            if (weight1 > 0) {
                sources.push(level1)
                weights.push(weight1)
            }
            if (weight2 > 0) {
                sources.push(level2)
                weights.push(weight2)
            }
            if (weight3 > 0) {
                sources.push(level3)
                weights.push(weight3)
            }
            if (weight4 > 0) {
                sources.push(level4)
                weights.push(weight4)
            }
            if (weight5 > 0) {
                sources.push(level5)
                weights.push(weight5)
            }
            if (weight6 > 0) {
                sources.push(level6)
                weights.push(weight6)
            }
            for (let j = sources.length; j < 6; j++) {
                sources.push(dummy)
                weights.push(0.0)
            }
            source1 = sources[0]
            source2 = sources[1]
            source3 = sources[2]
            source4 = sources[3]
            source5 = sources[4]
            source6 = sources[5]
            weight1 = weights[0]
            weight2 = weights[1]
            weight3 = weights[2]
            weight4 = weights[3]
            weight5 = weights[4]
            weight6 = weights[5]
        }
        Component.onCompleted: calculateWeights()
        onLodChanged: calculateWeights()
        fragmentShader: "qrc:/qt/qml/SmoothUI/Controls/shaders/fastblur.frag.qsb"
    }
}
