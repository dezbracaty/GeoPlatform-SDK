/*!
\qmltype PaneItemHeader
\inqmlmodule SmoothUI.Controls
\brief A section header label in a navigation pane.

Provides a text header used to label groups of navigation
items with visibility and position tracking.
*/
import QtQuick
import SmoothUI.impl

Objects {
    id: control
    //! \brief Section header title text.
    property string title
    //! \brief Whether the header is visible.
    property bool visible: true
    //! \brief Whether this header belongs to the footer section (internal).
    property bool __footer: false
    //! \brief Reference to the parent expander item (internal).
    property var __parent
    //! \brief Index assigned during items flattening (internal).
    property var __index
}
