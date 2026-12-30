#pragma once

#include <BaseID.hpp>
#include <TransDBTypes.hpp>

#include <cstdint>
#include <string>

namespace GeoPlatform::Document {

enum class ChangeType : std::uint32_t {
    UNKNOWN = 0,
    OBJECT_CREATED = 1,
    OBJECT_DELETED = 2,
    PROPERTY_CHANGED = 10
};

struct DocumentChange {
    DBInstanceID id;
    trans::TypeID dbType{};
    ChangeType changeType{ChangeType::UNKNOWN};
    std::string propertyName;
    // Captured before the ownership edge is removed during deletion.
    DBInstanceID ownerId;
};

} // namespace GeoPlatform::Document
