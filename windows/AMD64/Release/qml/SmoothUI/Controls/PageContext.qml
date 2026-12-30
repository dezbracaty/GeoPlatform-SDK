/*!
\qmltype PageContext
\inqmlmodule SmoothUI.Controls
\brief Provides page-level context data for routing.

Carries navigation state including the current route path, URL,
arguments, and singleton status for use with PageRouter.
*/
import QtQuick

QtObject {
    id: control
    //! \brief The route path identifier.
    property var path
    //! \brief The URL of the current page.
    property var url
    //! \brief Navigation arguments passed to the page.
    property var argument
    //! \brief Whether this is a singleton page (cached instance).
    property bool singleton
    //! \brief Reference to the owning StackView/page view.
    property var view
    //! \brief Reference to the PageRouter managing navigation.
    property var router
    //! \brief Emitted when the page becomes active.
    signal activated
    //! \brief Emitted when the page becomes inactive.
    signal deactivated
    //! \brief Emitted when the page is about to become active.
    signal activating
    //! \brief Emitted when the page is about to become inactive.
    signal deactivating
}
