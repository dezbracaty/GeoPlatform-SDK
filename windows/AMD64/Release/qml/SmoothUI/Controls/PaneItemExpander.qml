/*!
\qmltype PaneItemExpander
\inqmlmodule SmoothUI.Controls
\brief An expandable section header in a navigation pane.

Provides a group header with tap/right-tap interaction, icon,
and title for expandable navigation sections.
*/
import QtQuick
import QtQuick.Controls
import SmoothUI.impl

Objects {
    id: control
    //! \brief Emitted when the expander header is tapped.
    signal tap
    //! \brief Emitted on right-click with position info.
    signal rightTap()
    //! \brief Whether the item can be tapped/interacted with.
    property var canTap
    //! \brief Display title of the expander section.
    property string title
    //! \brief Spacing between icon and title text.
    property int iconSpacing: 14
    //! \brief The expander icon.
    property alias icon: d.icon
    //! \brief Icon color.
    property var iconColor: undefined
    //! \brief Unique key identifying this expander.
    property var key
    //! \brief Font family for the icon.
    property string iconFamily: FluentIcons.fontLoader.name
    //! \brief Whether the expander section is visible.
    property bool visible: true
    //! \brief Whether the expander is enabled for interaction.
    property bool enabled: true
    //! \brief Whether the expander section is currently expanded.
    property bool __expanded: false
    //! \brief Reference to the parent expander item.
    property var __parent
    //! \brief Index assigned during items flattening.
    property var __index
    property Action __action: Action{
        id: d
        icon.width: 16
        icon.height: 16
    }
    //! \brief Total notification count from all child items.
    property int count: {
        var sum = 0
        for(var i=0;i<children.length;i++){
            var item = children[i]
            if(item instanceof PaneItem || item instanceof PaneItemExpander){
                sum = sum + item.count
            }
        }
        return sum
    }
}
