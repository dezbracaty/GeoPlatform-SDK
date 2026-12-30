pragma Singleton

import QtQuick
import SmoothUI.impl

/*!
    \qmltype WindowRouter
    \inqmlmodule SmoothUI.Controls
    \brief Manages window routing/navigation for multi-window apps
*/

QtObject {
    //! \brief The registered route map
    property var routes : ({})
    //! \brief The list of managed windows
    property var windows: []
    //! \brief Register a window in the router
    function addWindow(window){
        if(!window.transientParent){
            windows.push(window)
        }
    }
    //! \brief Remove and delete a managed window
    function removeWindow(win) {
        if(!win.transientParent){
            var index = windows.indexOf(win)
            if (index !== -1) {
                windows.splice(index, 1)
                win.deleteLater()
            }
        }
    }
    //! \brief Exit the application with a return code
    function exit(retCode){
        for(var i =0 ;i< windows.length; i++){
            var win = windows[i]
            win.deleteLater()
        }
        windows = []
        Qt.exit(retCode)
    }
    //! \brief Navigate to a route, creating or reusing the window
    function go(route,argument={},windowRegister = undefined){
        if(!routes.hasOwnProperty(route)){
            console.error("Not Found Route",route)
            return
        }
        var windowComponent = Qt.createComponent(routes[route])
        if (windowComponent.status !== Component.Ready) {
            console.error(windowComponent.errorString())
            return
        }
        var properties = {}
        properties.__route = route
        if(windowRegister){
            properties.__windowRegister = windowRegister
        }
        var win = undefined
        for(var i =0 ;i< windows.length; i++){
            var item = windows[i]
            if(route === item.__route){
                win = item
                break
            }
        }
        if(win){
            var launchMode = win.launchMode
            if(launchMode === WindowType.SingleInstance){
                win.newInit(argument)
                win.show()
                if(win instanceof FramelessWindow){
                    win.topmost = !win.topmost
                    win.topmost = !win.topmost
                }else{
                    win.raise()
                }
                win.requestActivate()
                return
            }else if(launchMode === WindowType.SingleTask){
                win.close()
            }
        }
        win = windowComponent.createObject(null,properties)
        win.init(argument)
        if(windowRegister){
            windowRegister.__to = win
        }
    }
}
