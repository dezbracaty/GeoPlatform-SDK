#pragma once

#include "RenderPickService.hpp"
#include "IRenderPickCapability.hpp"

#include <QSize>

namespace GeoPlatform::Rendering {

struct PickViewportMetrics {
    QSizeF logicalSize;
    QSize physicalSize;
    qreal devicePixelRatio{1};
    bool operator==(const PickViewportMetrics&) const = default;
};

struct RenderPickAttachment {
    RenderViewId viewId;
    DBInstanceID windowId;
    std::uint64_t generation;
    RendererRole role;
    PickViewportMetrics metrics;
    bool active;
    std::shared_ptr<IRenderPickCapability> capability;
};

// Presentation hosts register their current Session here. Standard Qt Quick
// RenderViews register automatically. Non-Qt hosts can use the same router
// for their own sessions and must detach before retiring the Session.
// Initialize renderPickService() on the GUI thread before installing an
// attachment. Allocate each logical view ID once and use a strictly newer
// generation whenever its renderer is replaced.
class RenderPickViewportHost {
public:
    static RenderViewId allocateViewId() noexcept;
    static void attach(const RenderPickAttachment& attachment);
    static void detach(RenderViewId viewId, std::uint64_t generation);
    static void updateMetrics(RenderViewId viewId, std::uint64_t generation,
                              const PickViewportMetrics& metrics);
    static void setActive(RenderViewId viewId, std::uint64_t generation, bool active);
};

} // namespace GeoPlatform::Rendering
