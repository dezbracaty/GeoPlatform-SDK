/*!
\qmltype PaneItemSeparator
\inqmlmodule SmoothUI.Controls
\brief A visual separator between navigation pane items.

Provides a thin divider line used to visually separate groups
of navigation items with visibility control.
*/
import QtQuick
import SmoothUI.impl

Objects {
    id: control
    //! \brief Whether the separator is visible.
    property bool visible: true
    //! \brief Whether this separator belongs to the footer section (internal).
    property bool __footer: false
    //! \brief Reference to the parent expander item (internal).
    property var __parent
    //! \brief Index assigned during items flattening (internal).
    property var __index
}