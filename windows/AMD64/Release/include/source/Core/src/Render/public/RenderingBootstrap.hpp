#pragma once

#include <QtGlobal>

#include <functional>

class QObject;
class QString;

namespace GeoPlatform::Rendering {

void configureRenderDbRefreshReporter(std::function<void()> reporter);
void reportRenderDbRefreshed();

void configureGraphicsBeforeApplication();
void configureGraphicsAfterApplication();
// Request a fresh synchronized output from a bound viewport on the GUI thread.
bool requestViewFrame(qulonglong viewId, QObject* lifetime,
                      std::function<void(const QString&)> completion,
                      QString& error);

} // namespace GeoPlatform::Rendering
