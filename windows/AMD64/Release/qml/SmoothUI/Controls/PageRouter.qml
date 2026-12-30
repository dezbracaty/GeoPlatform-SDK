/*!
\qmltype PageRouter
\inqmlmodule SmoothUI.Controls
\brief Manages page-based navigation and routing.

Provides a routing system that maps path strings to page URLs,
with signal-based navigation, route validation, and argument passing.
*/
import QtQuick

QtObject {
    id: control
    //! \brief The route table mapping paths to page URLs.
    property var routes: ({})
    //! \brief Emitted when a navigation request is made to a route.
    signal sendRouter(string val,var argument)
    //! \brief Navigates to the specified route path with optional arguments.
    function go(path,argument={}){
        sendRouter(path,argument)
    }
    //! \brief Resolves a route path to its corresponding URL.
    function toUrl(path){
        var val = routes[path]
        if(!val){
            throw new Error(`Route '${path}' not found!`)
        }
        var url
        if(typeof val === 'string'){
            url = val
        }else if(typeof val === 'object'){
            url = val.url
        }else{
            throw new Error(`Type val is not supported!`)
        }
        return url
    }
}
