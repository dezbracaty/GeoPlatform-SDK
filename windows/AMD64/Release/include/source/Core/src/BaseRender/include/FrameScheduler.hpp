#pragma once

#include "FramePolicy.hpp"

#include <QObject>
#include <QTimer>

#include <cstdint>
#include <functional>
#include <mutex>

namespace GeoPlatform::Rendering {

enum class FrameAttempt { Submitted, Blocked, Retry, Failed };

// One scheduler per render worker. Requests and notifications may come from
// any thread. The producer runs on the worker's event loop and owns GPU
// resources. A blocked producer must notify when capacity can change.
class FrameScheduler final : public QObject {
public:
    using ProduceFrame = std::function<FrameAttempt()>;

    FrameScheduler(QObject* worker, ProduceFrame produce);

    void start();
    void requestFrame();
    void notifyRenderOpportunity();
    void setPolicy(FramePolicy policy);
    void setSuspended(bool suspended);
    void stop();

private:
    using Clock = std::chrono::steady_clock;

    void scheduleLocked();
    void dispatch();
    void cancelDelayLocked();

    const ProduceFrame m_produce;
    std::mutex m_mutex;
    FramePolicy m_policy;
    bool m_started{false};
    bool m_stopped{false};
    bool m_suspended{false};
    bool m_pending{false};
    bool m_scheduled{false};
    bool m_blocked{false};
    bool m_delayPending{false};
    std::uint64_t m_opportunities{0};
    Clock::time_point m_lastSubmission{};
    QTimer m_delayTimer;
};

} // namespace GeoPlatform::Rendering
