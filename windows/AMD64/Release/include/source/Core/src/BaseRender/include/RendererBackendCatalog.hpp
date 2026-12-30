#pragma once

#include "IRendererBackendFactory.hpp"

#include <QHash>
#include <QStringList>
#include <QStringView>

#include <cstdint>
#include <memory>
#include <mutex>

namespace GeoPlatform::Rendering {

class RendererBackendCatalog final {
public:
    static RendererBackendCatalog& instance();

    bool registerFactory(std::shared_ptr<IRendererBackendFactory> factory);

    [[nodiscard]] std::shared_ptr<const IRendererBackendFactory> find(
        QStringView backendId) const;
    [[nodiscard]] QStringList backendIds() const;
    static QString normalizedId(QStringView backendId);

    struct RegistrationFailure {
        std::uint64_t sequence{};
        QString reason;
    };
    [[nodiscard]] RegistrationFailure registrationFailure() const;

private:
    RendererBackendCatalog() = default;

    mutable std::mutex m_mutex;
    QHash<QString, std::shared_ptr<IRendererBackendFactory>> m_factories;
    QStringList m_registrationOrder;
    RegistrationFailure m_registrationFailure;
};

} // namespace GeoPlatform::Rendering
