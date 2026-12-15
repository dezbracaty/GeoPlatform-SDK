/*!
\qmltype FramelessWindow
\inqmlmodule SmoothUI.Controls
\brief A frameless window with native title bar integration.

Provides a custom window chrome with optional AppBar title bar,
frameless drag regions, and configurable launch mode, sizing,
and window effects (mica/acrylic).
*/
import QtQuick
import QtQuick.Controls
import SmoothUI.impl
import SmoothUI.Controls as SmoothAnimations

LifecycleWindow {
    id: control
    SmoothUI.theme: Theme.of(control)
    //! \brief The initial page/item to display in the window.
    required property var initialItem
    //! \brief The container item holding the main content.
    property alias containerItem: layout_container
    //! \brief The Frameless helper for window chrome management.
    property alias framelessHelper: frameless
    //! \brief The launch mode (Standard, etc.).
    property int launchMode: WindowType.Standard
    //! \brief Whether the window fits AppBar windows layout.
    property bool fitsAppBarWindows: false
    //! \brief Whether the window stays on top of others.
    property bool topmost: false
    //! \brief Whether the window has a fixed, non-resizable size.
    property bool fixSize: false
    //! \brief The AppBar title bar component.
    property AppBar appBar: AppBar{
        showMaximize: !control.fixSize
        windowTitle: control.title
    }
    property int __margins: 0
    property int __borderWidth: 0
    property var __windowRegister
    property string __route
    //! \brief Background component for the window.
    property Component background: comp_background
    //! \brief Whether the window is destroyed automatically on close.
    property bool autoDestroy: true
    //! \brief Window effect type (Normal, Mica, Acrylic, etc.).
    property int windowEffect: WindowEffectType.Normal
    //! \brief Whether to use Qt native frameless window on Linux.
    property bool useQtFrameless: Qt.platform.os === "linux"
    //! \brief Emitted when the window is initialized with arguments.
    signal init(var argument)
    //! \brief Emitted on re-initialization with new arguments.
    signal newInit(var argument)
    SmoothUI.dark: Theme.dark
    SmoothUI.primaryColor: Theme.primaryColor
    //! \brief Callback invoked when the window is closing.
    property var onCloseListener: function(event){
        if(autoDestroy){
            WindowRouter.removeWindow(control)
        }else{
            control.hide()
            event.accepted = false
        }
    }
    color: {
        if(Qt.platform.os === "windows"){
            return Colors.transparent
        }
        return control.SmoothUI.theme.res.micaBackgroundColor
    }
    Component.onCompleted: {
        WindowRouter.addWindow(control)
        if(appBar && Number(appBar.width) === 0){
            appBar.width = Qt.binding(function(){ return control.width })
        }
    }
    Component.onDestruction: {
        frameless.onDestruction()
    }
    Component{
        id: comp_background
        Rectangle{
            color: {
                if(Qt.platform.os === "windows" && windowEffect !== WindowEffectType.Normal && Tools.isWindows11OrGreater()){
                    return Colors.transparent
                }
                return control.SmoothUI.theme.res.micaBackgroundColor
            }
        }
    }
    Connections{
        target: control
        function onClosing(event){onCloseListener(event)}
    }
    AutoLoader{
        anchors.fill: parent
        sourceComponent: control.background
    }
    Frameless{
        id: frameless
        appbar: control.appBar
        topmost: control.topmost
        fixSize: control.fixSize
        buttonMaximized: control.appBar?.buttonMaximized??null
        dark: control.SmoothUI.dark
        windowEffect: control.windowEffect
        useQtFrameless: control.useQtFrameless
    }
    Item{
        id: layout_container
        anchors.fill: parent
        anchors.margins: __margins
        HotLoader{
            id: loader_container
            SmoothUI.dark: control.SmoothUI.dark
            SmoothUI.primaryColor: control.SmoothUI.primaryColor
            focus: true
            anchors{
                fill: parent
                topMargin: fitsAppBarWindows ? 0 : layout_appbar.height
            }
            source: {
                if(control.initialItem){
                    return Qt.resolvedUrl(control.initialItem,control)
                }
                return ""
            }
        }
        Item{
            id: layout_appbar
            data: [appBar]
            width: parent.width
            height: childrenRect.height
            visible: !frameless.disabled
            y: control.visibility === Window.FullScreen ? -childrenRect.height : 0
            Behavior on y {
                SmoothAnimations.NumberAnimation{
                    duration: Theme.slowAnimationDuration
                    easing.type: Theme.animationCurve
                }
            }
        }
    }
    Rectangle{
        anchors.fill: parent
        visible: __borderWidth > 0 && control.visibility !== Window.FullScreen
        color: Colors.transparent
        border.width: __borderWidth
        border.color: control.SmoothUI.theme.res.controlStrokeColorDefault
    }
    //! \brief Makes the given item ID pass-through for hit testing.
    function setHitTestVisible(id){
        frameless.setHitTestVisible(id)
    }
    //! \brief Shows the window maximized.
    function showMaximized(){
        frameless.showMaximized()
    }
    //! \brief Shows the window minimized.
    function showMinimized(){
        frameless.showMinimized()
    }
    //! \brief Restores the window to normal size.
    function showNormal(){
        frameless.showNormal()
    }
    //! \brief Shows the window in full screen.
    function showFullScreen(){
        frameless.showFullScreen()
    }
    //! \brief Schedules the window for deferred destruction.
    function deleteLater(){
        Tools.deleteLater(control)
    }
    //! \brief Sets a result value for the window register.
    function setResult(data){
        if(__windowRegister){
            __windowRegister.setResult(data)
        }
    }
}
