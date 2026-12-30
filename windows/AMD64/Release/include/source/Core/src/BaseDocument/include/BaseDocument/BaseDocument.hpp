#pragma once

#include "DocumentRelations.hpp"

#include <cstddef>
#include <vector>

namespace GeoPlatform::Document {

// One active document owns the process-wide TransDB transaction context.
// Serialize edits and rule registration on the caller's side. Observers run
// synchronously on the calling thread and may query or edit the document.
class BaseDocument final {
public:
    enum class CreationHistory { Record, Skip };
    enum class ListenerErrors { Propagate, Isolate };
    using SubscriptionId = std::size_t;
    using ChangeListener = std::function<void(const DocumentChange&)>;

    struct OwnershipEdge {
        DBInstanceID parentId;
        DBInstanceID childId;
        std::string relationName;
    };

    struct DependencyRelationEdge {
        DBInstanceID sourceId;
        DBInstanceID targetId;
        std::string relationName;
    };

    BaseDocument();
    ~BaseDocument();
    BaseDocument(const BaseDocument&) = delete;
    BaseDocument& operator=(const BaseDocument&) = delete;

    // Creation observers can query the registered object and its initialized
    // relations before receiving property notifications for that object.
    bool registerObject(DBInstanceID id, trans::TypeID type, std::shared_ptr<trans::TransDB> object,
                        CreationHistory history = CreationHistory::Record);
    // A removal that would delete an object during its creation notification
    // is accepted and runs after that notification finishes for all observers.
    // History records the removal in the transaction active when it runs.
    // Observer and relation callback failures during removal are reported after cleanup.
    bool removeObject(DBInstanceID id);
    std::shared_ptr<trans::TransDB> getObject(DBInstanceID id, trans::TypeID expectedType = {}) const;
    std::vector<std::shared_ptr<trans::TransDB>> getObjects(trans::TypeID type = {}) const;
    std::vector<DBInstanceID> objectIds(trans::TypeID type = {}) const;
    trans::TypeID objectType(DBInstanceID id) const;

    bool registerOwnershipRule(trans::TypeID parentType, trans::TypeID childType,
                               const std::string& relationName, bool many,
                               DBRelationDeletePolicy deletePolicy);
    bool registerDependencyRule(trans::TypeID sourceType, trans::TypeID targetType,
                                const std::string& relationName, const std::string& ruleName,
                                std::set<std::string> watchedProperties, DBRelationUpdateFunction update,
                                DBRelationAttachFunction attach = {}, DBRelationDetachFunction detach = {});
    bool registerParentReference(trans::TypeID childType, const std::string& fieldName,
                                 trans::TypeID parentType, const std::string& relationName);
    bool registerDependencyReference(trans::TypeID targetType, const std::string& fieldName,
                                     trans::TypeID sourceType, const std::string& relationName);
    bool attachOwnedChild(const DBInstanceID& parentId, const DBInstanceID& childId,
                          const std::string& relationName);
    bool detachOwnedChild(const DBInstanceID& childId);
    DBInstanceID getOwner(const DBInstanceID& childId) const;
    std::vector<DBInstanceID> getOwnedChildren(const DBInstanceID& parentId,
                                              const std::string& relationName = {}) const;
    std::vector<OwnershipEdge> getOwnershipEdges() const;
    std::vector<DependencyRelationEdge> getDependencyRelationEdges() const;
    void rebuildRelationsFromReferenceFields();

    // Call from an object's TransDB::setPropertyImpl override after writing the
    // value, so normal edits and history replay use the same notification path.
    void notifyPropertyChanged(DBInstanceID id, const trans::TransDB& source,
                               const std::string& fieldName = {}, ListenerErrors errors = ListenerErrors::Propagate);
    // Forward an invalidation from a property observer into that property's
    // publication batch. Without a batch this uses ordinary notification rules.
    void notifyDerivedPropertyChanged(DBInstanceID id, const trans::TransDB& target, const std::string& fieldName);
    SubscriptionId subscribe(ChangeListener listener);
    void unsubscribe(SubscriptionId id);
    void flushPendingChanges();

    // TransactionGuard provides transaction scopes. Commit publishes queued
    // changes. Rollback discards queued edits and publishes restored values.
    bool undo();
    bool redo();
    bool canUndo() const;
    bool canRedo() const;

private:
    struct Impl;
    std::unique_ptr<Impl> m_impl;
};

} // namespace GeoPlatform::Document
