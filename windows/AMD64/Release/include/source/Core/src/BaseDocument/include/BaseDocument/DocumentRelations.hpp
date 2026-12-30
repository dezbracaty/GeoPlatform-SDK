#pragma once

#include "DocumentChange.hpp"
#include <functional>
#include <memory>
#include <set>
#include <string>

namespace trans { class TransDB; }

namespace GeoPlatform::Document {

enum class DBRelationDeletePolicy {
    DetachChild,
    CascadeDelete
};

enum class DBRelationDetachReason {
    ExplicitDetach,
    SourceDeleted,
    TargetDeleted,
    UndoRedo
};

struct DBRelationUpdateContext {
    DBInstanceID sourceId;
    DBInstanceID targetId;
    std::shared_ptr<trans::TransDB> source;
    std::shared_ptr<trans::TransDB> target;
    ChangeType changeType = ChangeType::UNKNOWN;
    std::string propertyName;
    std::string relationName;
    std::string ruleName;

    template <typename T>
    std::shared_ptr<T> sourceAs() const {
        return std::dynamic_pointer_cast<T>(source);
    }

    template <typename T>
    std::shared_ptr<T> targetAs() const {
        return std::dynamic_pointer_cast<T>(target);
    }
};

using DBRelationUpdateFunction = std::function<void(DBRelationUpdateContext&)>;

struct DBRelationAttachContext {
    DBInstanceID sourceId;
    DBInstanceID targetId;
    std::shared_ptr<trans::TransDB> source;
    std::shared_ptr<trans::TransDB> target;
    std::string relationName;
    std::string ruleName;

    template <typename T>
    std::shared_ptr<T> sourceAs() const {
        return std::dynamic_pointer_cast<T>(source);
    }

    template <typename T>
    std::shared_ptr<T> targetAs() const {
        return std::dynamic_pointer_cast<T>(target);
    }
};

using DBRelationAttachFunction = std::function<void(DBRelationAttachContext&)>;

struct DBRelationDetachContext {
    DBInstanceID sourceId;
    DBInstanceID targetId;
    std::shared_ptr<trans::TransDB> source;
    std::shared_ptr<trans::TransDB> target;
    std::string relationName;
    std::string ruleName;
    DBRelationDetachReason reason = DBRelationDetachReason::ExplicitDetach;

    template <typename T>
    std::shared_ptr<T> sourceAs() const {
        return std::dynamic_pointer_cast<T>(source);
    }

    template <typename T>
    std::shared_ptr<T> targetAs() const {
        return std::dynamic_pointer_cast<T>(target);
    }
};

using DBRelationDetachFunction = std::function<void(DBRelationDetachContext&)>;

} // namespace GeoPlatform::Document
