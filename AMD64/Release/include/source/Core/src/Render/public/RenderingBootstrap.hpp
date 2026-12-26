#pragma once

#include <memory>
#include <functional>

class QObject;
class QString;

namespace GeoPlatform::Rendering {

class IRenderViewLifecycleSink;

void configureRenderDbRefreshReporter(std::function<void()> reporter);
void reportRenderDbRefreshed();

void configureGraphicsBeforeApplication();
void configureGraphicsAfterApplication();
void configureRenderViewLifecycleSink(
    std::shared_ptr<IRenderViewLifecycleSink> sink);

// Render-host internal access to the application-composed lifecycle port.
std::shared_ptr<IRenderViewLifecycleSink> renderViewLifecycleSink();

// Request a frame of the current active document view. The completion runs
// on the GUI thread after presentation, or with an error if the view is lost.
// Destroying lifetime cancels observation. Call after DB notification delivery.
bool requestActiveViewFrame(QObject* lifetime,
                            std::function<void(const QString&)> completion,
                            QString& error);

} // namespace GeoPlatform::Rendering
