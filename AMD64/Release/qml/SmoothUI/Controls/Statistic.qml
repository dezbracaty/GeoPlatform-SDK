import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SmoothUI.impl
import SmoothUI.Controls

/*!
    \qmltype Statistic
    \inqmlmodule SmoothUI.Controls
    \brief Displays a statistical value with label and trend
*/

Item {
    id: control

    SmoothUI.theme: Theme.of(control)

    //! \brief The numeric value to display
    property real value: 0
    //! \brief The title label text
    property string title: ""
    //! \brief Custom component for the title
    property Component titleItem
    //! \brief Prefix string for the value
    property var prefix
    //! \brief Custom component for the prefix
    property Component prefixItem
    //! \brief Suffix string for the value
    property var suffix
    //! \brief Custom component for the suffix
    property Component suffixItem
    //! \brief Decimal precision for the formatted value
    property int precision: -1
    //! \brief Decimal separator character
    property string decimalSeparator: "."
    //! \brief Group separator character
    property string groupSeparator: ","
    //! \brief Custom formatter function for the value
    property var formatter: null
    //! \brief Font for the title
    property font titleFont: Typography.body
    //! \brief Font for the value
    property font valueFont: Typography.title
    //! \brief Color for the title
    property color titleColor: control.SmoothUI.theme.res.textFillColorSecondary
    //! \brief Color for the value
    property color valueColor: control.SmoothUI.theme.res.textFillColorPrimary
    //! \brief Color for the prefix
    property color prefixColor: control.SmoothUI.theme.res.textFillColorSecondary
    //! \brief Color for the suffix
    property color suffixColor: control.SmoothUI.theme.res.textFillColorSecondary
    //! \brief Whether to show a shimmer loading placeholder
    property bool loading: false
    //! \brief Spacing between title and value rows
    property int spacing: 4
    //! \brief Spacing between prefix, value, and suffix
    property int contentSpacing: 4
    //! \brief The formatted value string
    readonly property string formattedValue: {
        if (control.formatter && typeof control.formatter === "function") {
            return control.formatter(control.value)
        }
        return Tools.formatNumber(control.value, control.precision, control.decimalSeparator, control.groupSeparator)
    }

    implicitWidth: layout_column.implicitWidth
    implicitHeight: layout_column.implicitHeight

    Column {
        id: layout_column
        spacing: control.spacing
        width: control.width

        Loader {
            id: loader_title
            width: parent.width
            active: control.title !== "" || control.titleItem
            sourceComponent: control.titleItem || comp_title
        }

        Row {
            id: row_content
            spacing: control.contentSpacing
            visible: !control.loading

            Loader {
                id: loader_prefix
                active: (control.prefix !== undefined && control.prefix !== null) || control.prefixItem
                sourceComponent: control.prefixItem || comp_prefix
            }

            Label {
                id: label_value
                font: control.valueFont
                color: control.valueColor
                text: control.formattedValue
            }

            Loader {
                id: loader_suffix
                active: (control.suffix !== undefined && control.suffix !== null) || control.suffixItem
                sourceComponent: control.suffixItem || comp_suffix
            }
        }

        Loader {
            id: loader_shimmer
            active: control.loading
            sourceComponent: comp_shimmer
        }
    }

    Component {
        id: comp_title
        Label {
            font: control.titleFont
            color: control.titleColor
            text: control.title
        }
    }

    Component {
        id: comp_prefix
        Label {
            font: control.valueFont
            color: control.prefixColor
            text: control.prefix !== undefined ? String(control.prefix) : ""
        }
    }

    Component {
        id: comp_suffix
        Label {
            font: control.valueFont
            color: control.suffixColor
            text: control.suffix !== undefined ? String(control.suffix) : ""
        }
    }

    Component {
        id: comp_shimmer
        Row {
            spacing: control.contentSpacing
            Item { width: control.title !== "" ? 60 : 0; height: 14 }
            Rectangle {
                width: 120
                height: 30
                radius: control.SmoothUI.radius
                color: control.SmoothUI.theme.res.controlFillColorDefault
                Shimmer {
                    anchors.fill: parent
                    baseColor: parent.color
                }
            }
        }
    }
}
