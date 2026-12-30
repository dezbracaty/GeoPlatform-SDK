import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import SmoothUI.impl
import SmoothUI.Controls as SmoothAnimations

/*!
    \qmltype StackPage
    \inqmlmodule SmoothUI.Controls
    \brief A page managed by a StackView
*/

ContentPage {
    id: control
    padding: 0
    SmoothUI.theme: Theme.of(control)
    //! \brief The page router for navigation
    property PageRouter router
    //! \brief Transition animation for pop enter
    property alias popEnter: stack_view.popEnter
    //! \brief Transition animation for pop exit
    property alias popExit: stack_view.popExit
    //! \brief Transition animation for push enter
    property alias pushEnter: stack_view.pushEnter
    //! \brief Transition animation for push exit
    property alias pushExit: stack_view.pushExit
    //! \brief Transition animation for replace enter
    property alias replaceEnter: stack_view.replaceEnter
    //! \brief Transition animation for replace exit
    property alias replaceExit: stack_view.replaceExit
    header: Item{
        width: parent.width
        height: 60
        Breadcrumb{
            id: breadcrumb
            height: 36
            anchors{
                top: parent.top
                left: parent.left
                right: parent.right
                topMargin: 24
                leftMargin: 24
                rightMargin: 24
            }
            spacing: 12
            moreSize: 32
            moreSpacing: 12
            font: Typography.title
            separator: Icon{
                source: FluentIcons.graph_ChevronRightMed
                implicitHeight: 20
                implicitWidth: 20
                color: control.SmoothUI.theme.res.textFillColorTertiary
            }
            items: {
                var data = []
                for(var i=0;i<stack_view.depth;i++){
                    var loader = stack_view.get(i)
                    if(loader){
                        data.push({title:loader.title})
                    }
                }
                return data
            }
            onClickItem:
                (model)=>{
                    if(model.index+1!==count()){
                        control.popToIndex(model.index)
                    }
                }
        }
    }
    //! \brief Pop the stack to a specific index
    function popToIndex(index){
        if (index < 0 || index >= stack_view.depth) {
            console.warn("Index out of range")
            return
        }
        while (stack_view.depth > index + 1) {
            stack_view.pop()
        }
    }
    PageRouterView{
        id: stack_view
        anchors.fill: parent
        router: control.router
        skipCurrentCheck: true
        component LineAnimation: NumberAnimation {
            duration: Theme.fastAnimationDuration
            easing.type: Theme.animationCurve
        }
        popEnter: SmoothAnimations.Transition {
            LineAnimation { property: "x"; from: (control.mirrored ? -1.0 : 1.0) *  -control.width; to: 0 }
        }
        popExit: SmoothAnimations.Transition {
            LineAnimation { property: "x"; from: 0; to: (control.mirrored ? -1.0 : 1.0) * control.width }
        }
        pushEnter: SmoothAnimations.Transition {
            LineAnimation { property: "x"; from: (control.mirrored ? -1.0 : 1.0) * control.width; to: 0 }
        }
        pushExit: SmoothAnimations.Transition {
            LineAnimation { property: "x"; from: 0; to: (control.mirrored ? -1.0 : 1.0) * -control.width }
        }
        replaceEnter: SmoothAnimations.Transition {
            LineAnimation { property: "x"; from: (control.mirrored ? -1.0 : 1.0) * control.width; to: 0 }
        }
        replaceExit: SmoothAnimations.Transition {
            LineAnimation { property: "x"; from: 0; to: (control.mirrored ? -1.0 : 1.0) * -control.width }
        }
    }
}
