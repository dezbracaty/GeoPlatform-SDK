/*!
\qmltype Pagination
\inqmlmodule SmoothUI.Controls
\brief A page navigation control with page number display.

Provides a pagination bar with previous/next buttons and
page number indicators, emitting page requests on navigation.
*/
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SmoothUI.impl

Item {
    id: control
    SmoothUI.theme: Theme.of(control)
    //! \brief Accent color for active page indicator.
    property var accentColor: SmoothUI.theme.accentColor
    //! \brief Emitted when navigating to a specific page.
    signal requestPage(int page, int count)
    //! \brief Text for the previous page button.
    property string previousText: qsTr("<Previous")
    //! \brief Text for the next page button.
    property string nextText: qsTr("Next>")
    //! \brief The current page number (1-based).
    property int pageCurrent: 0
    //! \brief Total number of items across all pages.
    property int itemCount: 0
    //! \brief Number of page number buttons to display.
    property int pageButtonCount: 5
    //! \brief Total number of pages (computed from itemCount and items per page).
    property int pageCount: itemCount > 0 ? Math.ceil(itemCount / __itemPerPage) : 0
    //! \brief Number of items per page (internal).
    property int __itemPerPage: 10
    //! \brief Half of the page button count rounded up (internal).
    property int __pageButtonHalf: Math.floor(pageButtonCount / 2) + 1
    //! \brief Optional header component at the start of the pagination bar.
    property Component header: null
    //! \brief Optional footer component at the end of the pagination bar.
    property Component footer: null
    implicitHeight: 40
    implicitWidth: content.width
    Row {
        id: content
        height: control.height
        spacing: 10
        padding: 10
        Loader {
            sourceComponent: header
        }
        StandardButton {
            visible: control.pageCount > 1
            enabled: control.pageCurrent > 1
            text: control.previousText
            highlighted: checked
            onClicked: {
                control.calcNewPage(control.pageCurrent - 1)
            }
        }
        Row {
            spacing: 5
            StandardButton {
                property int pageNumber: 1
                visible: control.pageCount > 0
                checked: pageNumber === control.pageCurrent
                text: String(pageNumber)
                highlighted: checked
                onClicked: {
                    control.calcNewPage(pageNumber)
                }
            }
            Label {
                visible: (control.pageCount > control.pageButtonCount &&
                    control.pageCurrent > control.__pageButtonHalf)
                text: "..."
            }
            Repeater {
                id: button_repeator
                model: (control.pageCount < 2) ? 0 : (control.pageCount >= control.pageButtonCount) ? (control.pageButtonCount - 2) : (control.pageCount - 2)
                delegate: StandardButton {
                    property int  pageNumber: {
                        return (control.pageCurrent <= control.__pageButtonHalf)
                            ? (2 + index)
                            : (control.pageCount - control.pageCurrent <= control.pageButtonCount - control.__pageButtonHalf)
                                ? (control.pageCount - button_repeator.count + index)
                                : (control.pageCurrent + 2 + index - control.__pageButtonHalf)
                    }
                    text: String(pageNumber)
                    checked: pageNumber === control.pageCurrent
                    highlighted: checked
                    onClicked: {
                        control.calcNewPage(pageNumber)
                    }
                }
            }
            Label {
                visible: (control.pageCount > control.pageButtonCount &&
                    control.pageCount - control.pageCurrent > control.pageButtonCount - control.__pageButtonHalf)
                text: "..."
            }
            StandardButton {
                property int pageNumber: control.pageCount
                visible: control.pageCount > 1
                checked: pageNumber === control.pageCurrent
                text: String(pageNumber)
                highlighted: checked
                onClicked: {
                    control.calcNewPage(pageNumber)
                }
            }
        }
        StandardButton {
            visible: control.pageCount > 1
            enabled: control.pageCurrent < control.pageCount
            text: control.nextText
            highlighted: checked
            onClicked: {
                control.calcNewPage(control.pageCurrent + 1)
            }
        }
        Loader {
            sourceComponent: footer
        }
    }
    //! \brief Calculates and navigates to a new page if valid.
    function calcNewPage(page) {
        if (!page)
            return
        let page_num = Number(page)
        if (page_num < 1 || page_num > control.pageCount || page_num === control.pageCurrent)
            return
        control.pageCurrent = page_num
        control.requestPage(page_num, control.__itemPerPage)
    }
}
