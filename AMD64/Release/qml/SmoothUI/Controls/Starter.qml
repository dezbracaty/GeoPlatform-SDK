import QtQuick
import SmoothUI.impl

/*!
    \qmltype Starter
    \inqmlmodule SmoothUI.Controls
    \brief A starter/getting-started screen or overlay
*/

Objects {
    id: control
    SmoothUI.theme: Theme.of(control)
    //! \brief The application ID for checking singleton instance
    property string appId: "A053D1AE-AEA9-4105-B79C-B5F5BEDC9208"
    //! \brief Whether to enforce a single application instance
    property bool singleton: false
    //! \brief The locale for the starter
    property var locale: Qt.locale()
    //! \brief Emitted when an active application is detected
    signal activeApplicationChanged(string args)
    Component.onCompleted: {
        impl.init(control.locale)
        if(control.singleton && Qt.platform.os !== "wasm" && Qt.platform.os !== "android"){
            impl.checkApplication(control.appId)
        }
    }
    StarterImpl{
        id: impl
        onHandleDataChanged:
            (args)=>{
                control.activeApplicationChanged(args)
            }
    }
}
