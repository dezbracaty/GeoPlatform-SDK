/*!
\qmltype ParallaxView
\inqmlmodule SmoothUI.Controls
\brief Creates a parallax scrolling effect.

Moves a source item at a different rate than the scroll
position to create a depth illusion, with configurable
shift amounts and bound offsets.
*/
import QtQuick
import QtQuick.Controls
import SmoothUI.impl

Item {
    id: root
    //! \brief The source item to apply the parallax effect to.
    property Item source: null
    //! \brief Vertical shift amount for the parallax effect.
    property real verticalShift: 0
    //! \brief Start offset for vertical parallax in the source.
    property real verticalSourceStartOffset: 0
    //! \brief End offset for vertical parallax in the source.
    property real verticalSourceEndOffset: 0
    //! \brief Whether the vertical shift is clamped to maxVerticalShiftRatio.
    property bool isVerticalShiftClamped: true
    //! \brief Maximum vertical shift as a ratio of verticalShift.
    property real maxVerticalShiftRatio: 1.0
    //! \brief Whether vertical offset is Absolute or Relative.
    property int verticalSourceOffsetKind: ParallaxViewType.Absolute
    //! \brief Horizontal shift amount for the parallax effect.
    property real horizontalShift: 0
    //! \brief Start offset for horizontal parallax in the source.
    property real horizontalSourceStartOffset: 0
    //! \brief End offset for horizontal parallax in the source.
    property real horizontalSourceEndOffset: 0
    //! \brief Whether the horizontal shift is clamped to maxHorizontalShiftRatio.
    property bool isHorizontalShiftClamped: true
    //! \brief Maximum horizontal shift as a ratio of horizontalShift.
    property real maxHorizontalShiftRatio: 1.0
    //! \brief Whether horizontal offset is Absolute or Relative.
    property int horizontalSourceOffsetKind: ParallaxViewType.Absolute
    default property alias content: container_content.data
    clip: true
    Item {
        id: container_content
        property bool verticalEnabled: verticalShift !== 0
        property bool horizontalEnabled: horizontalShift !== 0
        width: parent.width
        height: parent.height
    }
    Connections {
        target: source
        function onContentYChanged() {
            if (!container_content.verticalEnabled || !source || !source.contentItem) return
            var startOffset = verticalSourceOffsetKind === ParallaxViewType.Relative  ?
                        verticalSourceStartOffset * source.height : verticalSourceStartOffset
            var endOffset = verticalSourceOffsetKind === ParallaxViewType.Relative ?
                        verticalSourceEndOffset * source.height : verticalSourceEndOffset
            var scrollableHeight = source.contentHeight - source.height
            var adjustedContentY = Math.max(0, source.contentY - startOffset)
            var adjustedScrollableHeight = scrollableHeight - startOffset - endOffset
            var progress = Math.min(1, Math.max(0, adjustedContentY / adjustedScrollableHeight))
            var shift = isVerticalShiftClamped ?
                        Math.min(maxVerticalShiftRatio, 1.0) * verticalShift * progress :
                        verticalShift * progress
            container_content.y = -shift
        }
        function onContentXChanged() {
            if (!container_content.horizontalEnabled || !source || !source.contentItem) return
            var startOffset = horizontalSourceOffsetKind === ParallaxViewType.Relative ?
                        horizontalSourceStartOffset * source.width : horizontalSourceStartOffset
            var endOffset = horizontalSourceOffsetKind === ParallaxViewType.Relative ?
                        horizontalSourceEndOffset * source.width : horizontalSourceEndOffset
            var scrollableWidth = source.contentWidth - source.width
            var adjustedContentX = Math.max(0, source.contentX - startOffset)
            var adjustedScrollableWidth = scrollableWidth - startOffset - endOffset
            var progress = Math.min(1, Math.max(0, adjustedContentX / adjustedScrollableWidth))
            var shift = isHorizontalShiftClamped ?
                        Math.min(maxHorizontalShiftRatio, 1.0) * horizontalShift * progress :
                        horizontalShift * progress
            container_content.x = -shift
        }
    }
}
