import QtQuick
import SmoothUI.impl

/*!
    \qmltype WindowResultLauncher
    \inqmlmodule SmoothUI.Controls
    \brief Utility for launching windows with result callbacks
*/

Item {
    id: control
    SmoothUI.theme: Theme.of(control)
    visible: false
    property var __from : Window.window
    property var __to
    //! \brief The route path to launch
    property var path
    //! \brief Emitted when the launched window returns a result
    signal result(var data)
    //! \brief Launch the target window with optional arguments
    function launch(argument = {}){
        WindowRouter.go(control.path,argument,control)
    }
    //! \brief Set the result data to return to the caller
    function setResult(data = {}){
        control.result(data)
    }
}
