import QtQuick
import SmoothUI.impl

/*!
    \qmltype SkeletonItem
    \inqmlmodule SmoothUI.Controls
    \brief A single skeleton placeholder shape for loading states.

    Renders an individual skeleton element (rectangle, circle, rounded rectangle,
    or text lines) that can be used inside a SkeletonView. The shimmer animation
    overlay is applied by the parent SkeletonView.
*/

Item {
    id: control

    SmoothUI.theme: Theme.of(control)

    //! \brief The skeleton shape type.
    //! Supported types: "rectangle", "circle", "rounded", "text".
    property string type: "rectangle"

    //! \brief The fill color of the skeleton bone (derived from theme).
    property color boneColor: control.SmoothUI.theme.res.dividerStrokeColorDefault
    //! \brief Corner radius for "rounded" type or any shape.
    property real radius: control.SmoothUI.radius

    //! \brief Number of lines (only for "text" type).
    property int lines: 3
    //! \brief Spacing between lines (only for "text" type).
    property real lineSpacing: 8
    //! \brief The width of each line as a fraction of the parent width.
    ///        If an array, each element specifies the width of the corresponding line.
    ///        If a number, all lines use the same width fraction. Default 0.8 means 80%.
    property var lineWidth: [0.9, 0.75, 0.6]
    //! \brief Height of each line (only for "text" type).
    property real lineHeight: 12

    //! \brief Whether this skeleton is currently visible.
    property bool show: true

    implicitWidth: {
        if (control.type === "text") {
            return 200
        }
        return 60
    }
    implicitHeight: {
        if (control.type === "text") {
            return control.lines * control.lineHeight + (control.lines - 1) * control.lineSpacing
        }
        return 60
    }
    visible: control.show

    QtObject {
        id: d
        readonly property bool isText: control.type === "text"
        readonly property bool isCircle: control.type === "circle"
        readonly property bool isRounded: control.type === "rounded"
    }

    // Rectangle shape (fallback)
    Rectangle {
        id: shape_rect
        anchors.fill: parent
        visible: !d.isText
        radius: {
            if (d.isCircle) return Math.min(width, height) / 2
            if (d.isRounded) return control.radius
            return 0
        }
        color: control.boneColor
    }

    // Text lines shape
    Column {
        id: text_lines
        visible: d.isText
        anchors.fill: parent
        spacing: control.lineSpacing
        topPadding: 0

        Repeater {
            model: control.lines
            delegate: Rectangle {
                required property int index
                width: {
                    var widths = typeof control.lineWidth === "number"
                        ? [control.lineWidth]
                        : control.lineWidth
                    if (index < widths.length) {
                        return parent.width * widths[index]
                    }
                    // Last line usually shorter
                    return parent.width * (index === control.lines - 1 ? 0.5 : 0.8)
                }
                height: control.lineHeight
                radius: height / 2
                color: control.boneColor
            }
        }
    }
}
