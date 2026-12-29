/*!
\qmltype RefreshGridView
\inqmlmodule SmoothUI.Controls
\brief A grid view with pull-to-refresh support.

Provides a GridView with pull-to-refresh gesture, custom
refresh header/footer, and pull-to-refresh indicator.
*/
import QtQuick
import SmoothUI
import SmoothUI.impl
import SmoothUI.Controls as SmoothAnimations

GridView {
    id: control
    SmoothUI.theme: Theme.of(control)
    header: headerVisible ? comp_header : null
    footer: footerVisible ? comp_footer : null
    //! \brief Text shown when pulling down to refresh.
    property string pullToRefreshText: qsTr("Pull to refresh")
    //! \brief Text shown when ready to release to refresh.
    property string releaseToRefreshText: qsTr("Release to refresh")
    //! \brief Text shown while refreshing.
    property string refreshingText: qsTr("Refreshing...")
    //! \brief Text shown when pulling up to load more.
    property string pullToLoadMoreText: qsTr("Pull to load more")
    //! \brief Text shown when ready to release to load more.
    property string releaseToLoadMoreText: qsTr("Release to load")
    //! \brief Text shown while loading more items.
    property string loadingMoreText: qsTr("Loading...")
    //! \brief Whether the refresh header is visible.
    property bool headerVisible: false
    //! \brief Whether the load-more footer is visible.
    property bool footerVisible: false
    //! \brief Whether the refresh header is in the holding (refreshing) state.
    property bool headerHold: false
    //! \brief Whether the load-more footer is in the holding (loading) state.
    property bool footerHold: false
    //! \brief Height of the refresh header.
    property int  headerHeight: 32
    //! \brief Height of the load-more footer.
    property int footerHeight: 32
    enum MoveDirection{
        NoMove,
        UpToDown,
        DownToUp
    }
    //! \brief Whether to automatically trigger refresh on startup.
    property bool autoRefresh: false
    //! \brief Current drag direction (UpToDown or DownToUp).
    property int moveDirection: RefreshGridView.NoMove
    //! \brief The contentY value when the drag started.
    property real moveStartContentY: 0
    //! \brief Whether the pull distance exceeds the threshold to trigger refresh.
    property bool readyToRefresh: false
    //! \brief Whether the pull distance exceeds the threshold to trigger load more.
    property bool readyToLoadMore: false
    //! \brief Emitted when a refresh should be performed.
    signal refresh
    //! \brief Emitted when more items should be loaded.
    signal loadMore
    Component{
        id: comp_header
        Item{
            width: control.width
            height: control.headerHeight
            Row{
                anchors.centerIn: parent
                spacing: 10
                Icon{
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14
                    height: 14
                    source: FluentIcons.graph_Down
                    rotation: readyToRefresh ? 180 : 0
                    Behavior on rotation{
                        SmoothAnimations.NumberAnimation{
                            duration: Theme.fastAnimationDuration
                            easing.type: Theme.animationCurve
                        }
                    }
                    visible: !headerHold
                }
                ProgressRing{
                    anchors.verticalCenter: parent.verticalCenter
                    visible: headerHold
                    width: 18
                    height: 18
                    strokeWidth: 3
                    indeterminate: true
                }
                Label{
                    anchors.verticalCenter: parent.verticalCenter
                    text: {
                        if (control.headerHold) {
                            control.refreshingText
                        } else if (control.readyToRefresh) {
                            control.releaseToRefreshText
                        } else {
                            control.pullToRefreshText
                        }
                    }
                }
            }
        }
    }
    Component{
        id: comp_footer
        Item{
            width: control.width
            height: control.footerHeight
            Row{
                spacing: 10
                anchors.centerIn: parent
                ProgressRing{
                    anchors.verticalCenter: parent.verticalCenter
                    width: 18
                    height: 18
                    strokeWidth: 3
                    indeterminate: control.footerHold
                }
                Label{
                    anchors.verticalCenter: parent.verticalCenter
                    text: {
                        if (control.footerHold) {
                            control.loadingMoreText
                        } else if (control.readyToLoadMore) {
                            control.releaseToLoadMoreText
                        } else {
                            control.pullToLoadMoreText
                        }
                    }
                }
            }

        }
    }
    Component.onCompleted: {
        if(autoRefresh){
            headerVisible = true
            headerHold = true
        }
    }
    onHeaderHoldChanged:{
        if(headerHold)
            control.refresh()
    }
    onFooterHoldChanged: {
        if(footerHold)
            control.loadMore()
    }
    onContentYChanged: {
        if(dragging){
            moveDirection = (contentY - moveStartContentY < 0) ? RefreshGridView.UpToDown : RefreshGridView.DownToUp
            switch(moveDirection){
            case RefreshGridView.UpToDown:
                if(contentY < -control.headerHeight){
                    readyToRefresh = true
                } else {
                    readyToRefresh = false
                }
                if(atYBeginning && !headerVisible && !footerVisible) {
                    headerVisible = true
                }
                break
            case RefreshGridView.DownToUp:
                var overshoot = contentHeight - (contentY + height)
                if(overshoot < -control.footerHeight){
                    readyToLoadMore = true
                } else {
                    readyToLoadMore = false
                }
                if(atYEnd && !headerVisible && !footerVisible) {
                    footerVisible = true
                }
                break
            default:
                break
            }
        }
    }
    onDraggingChanged: {
        dragging ? pullStart() : pullEnd()
    }
    //! \brief Record the starting contentY when a drag begins.
    function pullStart(){
        moveStartContentY = contentY
    }
    //! \brief Handle the end of a drag gesture.
    function pullEnd(){
        switch(moveDirection){
        case RefreshGridView.UpToDown:
            if(atYBeginning && headerVisible) {
                headerHold = true
            }else{
                headerVisible = false
                footerVisible = false
            }
            break
        case RefreshGridView.DownToUp:
            if(atYEnd && footerVisible) {
                footerHold = true
            }else{
                headerVisible = false
                footerVisible = false
            }
            break
        default:
            break
        }
        moveDirection = RefreshGridView.NoMove
    }
    //! \brief End the refresh operation and hide the header.
    function endRefresh(){
        headerVisible = false
        headerHold = false
    }
    //! \brief End the load-more operation and hide the footer.
    function endLoadMore(){
        footerVisible = false
        footerHold = false
    }
}
