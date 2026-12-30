#pragma once

#include <RendererInstanceContext.hpp>
#include <FramePolicy.hpp>
#include <ViewportFactory.hpp>

#include <QObject>
#include <QRectF>
#include <QSize>
#include <QString>
#include <QtQmlIntegration/qqmlintegration.h>

#include <memory>

class ThreadRendererQmlItem;

namespace GeoPlatform::Rendering {

struct RenderViewState {
    Q_GADGET
    QML_VALUE_TYPE(renderViewState)
    Q_PROPERTY(qulonglong id MEMBER id)
    Q_PROPERTY(int role READ roleValue)
    Q_PROPERTY(QString backendId MEMBER backendId)
    Q_PROPERTY(QRectF logicalGeometry MEMBER logicalGeometry)
    Q_PROPERTY(QSize physicalSize MEMBER physicalSize)
    Q_PROPERTY(qreal devicePixelRatio MEMBER devicePixelRatio)
    Q_PROPERTY(bool visible MEMBER visible)
    Q_PROPERTY(bool focused MEMBER focused)
    Q_PROPERTY(bool renderActive MEMBER renderActive)
    Q_PROPERTY(bool hasPresentedFrame MEMBER hasPresentedFrame)
    Q_PROPERTY(Phase phase MEMBER phase)

public:
    enum class Phase { Open, Closing, Closed };
    Q_ENUM(Phase)

    qulonglong id{0};
    RendererRole role{RendererRole::Compatibility};
    QString backendId;
    QRectF logicalGeometry;
    QSize physicalSize;
    qreal devicePixelRatio{1};
    bool visible{false};
    bool focused{false};
    bool renderActive{true};
    bool hasPresentedFrame{false};
    Phase phase{Phase::Open};

    int roleValue() const { return static_cast<int>(role); }
    bool operator==(const RenderViewState&) const = default;
};

class RenderViewportUse;

// A GUI-thread handle to one logical Qt Quick viewport. Its ID is independent
// of the instance IDs supplied by bindSource and survives scene-graph rebuilds.
class RenderView final : public QObject, public std::enable_shared_from_this<RenderView> {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(RenderViewState state READ state NOTIFY stateChanged FINAL)

public:
    RenderViewState state() const { return m_state; }
    FramePolicy framePolicy() const { return m_framePolicy; }
    void setFramePolicy(FramePolicy policy);

    // Bind the application's selected backend and ready source before the
    // first frame, on the GUI thread.
    bool bindSource(RendererInstanceContext context, ViewportFactory factory);
    Q_INVOKABLE void setRenderActive(bool active);
    Q_INVOKABLE void close();

signals:
    void stateChanged();
    void framePolicyChanged();

private:
    friend class ::ThreadRendererQmlItem;
    friend class RenderViewportUse;

    RenderView();
    void publishState(RenderViewState state);
    void viewportUseEnded();
    const ViewportFactory& boundFactory(const RenderViewportUse& use) const;

    Q_SIGNAL void sourceBound();
    Q_SIGNAL void closing();

    RenderViewState m_state;
    FramePolicy m_framePolicy;
    RendererInstanceContext m_context;
    std::shared_ptr<RenderViewportUse> m_viewportUse;
};

class RenderViewEvents final : public QObject {
    Q_OBJECT

signals:
    // Delivered on the GUI thread during component completion. Consumers may
    // bind synchronously, or later if their source is still being prepared.
    void viewCreated(RenderView* view);
};

RenderViewEvents& renderViewEvents();

} // namespace GeoPlatform::Rendering
