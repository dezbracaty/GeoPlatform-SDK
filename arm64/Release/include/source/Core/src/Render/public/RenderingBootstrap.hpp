#pragma once

#include <RenderPickTypes.hpp>

#include <functional>

namespace GPlatform::Rendering {

void configureRenderDbRefreshReporter(std::function<void()> reporter);
void reportRenderDbRefreshed();

void configureGraphicsBeforeApplication();
void configureGraphicsAfterApplication();
// Install before creating a viewport. Existing sessions keep their policy.
void configureRenderPickEligibility(PickEligibility eligibility);

PickEligibility renderPickEligibility();

} // namespace GPlatform::Rendering
