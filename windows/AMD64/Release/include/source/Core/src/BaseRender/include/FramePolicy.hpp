#pragma once

#include <chrono>
#include <optional>

namespace GeoPlatform::Rendering {

enum class FrameMode { Continuous, OnDemand };

struct FramePolicy {
    FrameMode mode{FrameMode::Continuous};
    std::optional<std::chrono::nanoseconds> minimumInterval;

    bool operator==(const FramePolicy&) const = default;
};

} // namespace GeoPlatform::Rendering
