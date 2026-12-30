#pragma once

#include "RendererRole.hpp"
#include "RenderPickTypes.hpp"

#include <QObject>
#include <QPoint>
#include <QSizeF>

#include <memory>

namespace GeoPlatform::Rendering {

using RenderViewId = qulonglong;
using PickChannelId = std::uint32_t;
enum class PickDelivery : std::uint8_t { OneShot, LatestOnly };

struct RenderPickSnapshot {
    RenderViewId viewId{};
    std::uint64_t attachmentGeneration{};
    std::uint64_t viewportRevision{};
    PickChannelId channel{};
    QPoint logicalPosition;
    PickDetail detail{PickDetail::Object};
    RenderPickResult result;
};

struct PickViewportInfo {
    RendererRole role;
    QSizeF logicalSize;
    PickFeatures features;
};

class RenderPickViewportHost;

// Use RenderView::state().id and item-local logical pixels. The windowId in
// the native result identifies the bound document window, not the RenderView.
class RenderPickService final : public QObject {
    Q_OBJECT

public:
    ~RenderPickService() override;
    std::optional<PickViewportInfo> viewport(RenderViewId viewId) const;

    // Zero means no request was accepted. Unsupported details on an attached
    // viewport receive a request ID and a queued Unsupported completion.
    std::uint64_t request(RenderViewId viewId, QPoint position, PickChannelId channel,
                          PickDetail detail, PickDelivery delivery = PickDelivery::OneShot);
    RenderPickResult pickBlocking(RenderViewId viewId, QPoint position, PickDetail detail,
                                  int timeoutMilliseconds = 250);
    void cancel(std::uint64_t requestId);

    // These snapshots describe completed results for the current attachment
    // and viewport metrics. Callers can revalidate business object state.
    std::optional<RenderPickSnapshot> cached(RenderViewId viewId, PickChannelId channel,
        PickDetail detail, QPoint position, int toleranceLogicalPixels = 0) const;
    std::optional<RenderPickSnapshot> latest(RenderViewId viewId, PickChannelId channel,
                                            PickDetail detail) const;

signals:
    void pickCompleted(const GeoPlatform::Rendering::RenderPickSnapshot& snapshot);

private:
    friend RenderPickService& renderPickService();
    friend class RenderPickViewportHost;
    RenderPickService();
    void complete(RenderViewId viewId, std::uint64_t generation, const RenderPickResult& result);

    struct State;
    std::unique_ptr<State> m_state;
};

// Initialize and use the service on the GUI thread. The Render Qt Quick item
// also initializes it before the scene graph can attach a backend.
RenderPickService& renderPickService();

} // namespace GeoPlatform::Rendering

Q_DECLARE_METATYPE(GeoPlatform::Rendering::RenderPickSnapshot)
