#pragma once

#include "RendererBackendDescriptor.hpp"

#include <functional>
#include <memory>

namespace GeoPlatform::Rendering {

class IRendererSession;
struct RendererSessionCreateInfo;

struct ViewportFactory {
    RendererBackendDescriptor descriptor;
    std::function<std::shared_ptr<IRendererSession>(const RendererSessionCreateInfo&)> createSession;
};

} // namespace GeoPlatform::Rendering
