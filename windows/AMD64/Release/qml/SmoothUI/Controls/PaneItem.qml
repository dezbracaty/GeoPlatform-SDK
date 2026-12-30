/*!
\qmltype PaneItem
\inqmlmodule SmoothUI.Controls
\brief An item in a navigation pane.

Provides a navigation pane entry with title, tap/right-tap
signals, and configurable interaction behavior.
*/
import QtQuick
import QtQuick.Controls
import SmoothUI.impl

Objects {
    id: control
    //! \brief Emitted when the item is tapped/clicked.
    signal tap
    //! \brief Emitted on right-click with position info.
    signal rightTap()
    //! \brief Whether the item can be tapped/interacted with.
    property var canTap
    //! \brief Display title of the pane item.
    property string title
    //! \brief Spacing between icon and title text.
    property int iconSpacing: 14
    //! \brief Optional badge component for notifications.
    property Component infoBadge
    //! \brief Notification count displayed on the badge.
    property int count: 0
    //! \brief Whether the item is visible in the navigation pane.
    property bool visible: true
    //! \brief Unique key identifier for this item.
    property var key
    //! \brief The icon displayed for this item.
    property alias icon: d.icon
    //! \brief Font family for the icon glyph.
    property string iconFamily: FluentIcons.fontLoader.name
    //! \brief Optional custom icon color.
    property var iconColor: undefined
    //! \brief Whether the item is enabled for interaction.
    property bool enabled: true
    //! \brief Whether this item is placed in the footer section.
    property bool __footer: false
    //! \brief Reference to the parent expander item.
    property var __parent
    //! \brief Index assigned during items flattening.
    property var __index
    property Action __action: Action{
        id: d
        icon.width: 16
        icon.height: 16
    }
}
