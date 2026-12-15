/*!
\class SmoothUI
\inmodule SmoothUI.impl
\brief Provides attached properties for Fluent Design theme propagation.

SmoothUI is the core attached property manager for the Fluent UI framework.
It propagates theme settings (dark mode, accent color, radius, icon family)
through the component tree using QQuickAttachedPropertyPropagator.
Each QML control can access these properties via \c{control.SmoothUI.theme},
\c{control.SmoothUI.dark}, \c{control.SmoothUI.primaryColor}, etc.
*/
#pragma once

#include <QObject>
#include <QtQml>
#include <QWindow>
#include <QColor>
#include <QPointer>
#include <functional>
#include <QtQml/qqmlprivate.h>
#include "stdafx.h"

#if QT_VERSION < QT_VERSION_CHECK(6, 5, 0)
#  include <QtQuickControls2/private/qquickstyle_p.h>
class QQuickAttachedPropertyPropagator : public QQuickAttachedObject
{
protected:
    void initialize() {
        QQuickAttachedObject::init();
    }
};

#else
#  include <QtQuickControls2/QQuickAttachedPropertyPropagator>
#endif

class GlobalConfig
{
public:
    GlobalConfig()
    {
    }
    int radius = 6;
    int highlightMoveDuration = 167;
    QVariant primaryColor = "Colors.blue";
    QColor textColor = QColor(255, 255, 255, 255);
    int minimumHeight = 400;
    QString iconFamily = "";
    bool dark = false;
};

class SmoothUI : public QQuickAttachedPropertyPropagator
{
    Q_OBJECT
    //! \brief The corner radius applied to controls.
    Q_PROPERTY_AUTO(int, radius)
    //! \brief The duration of highlight move animations in milliseconds.
    Q_PROPERTY_AUTO(int, highlightMoveDuration)
    //! \brief The current theme variant.
    Q_PROPERTY_AUTO(QVariant, theme)
    //! \brief The default text color for controls.
    Q_PROPERTY_AUTO(QColor, textColor)
    //! \brief The icon font family to use.
    Q_PROPERTY_AUTO(QString, iconFamily)
    //! \brief The minimum window height in pixels.
    Q_PROPERTY_AUTO(int, minimumHeight)
    //! \brief Whether dark mode is enabled.
    Q_PROPERTY(bool dark READ dark WRITE setDark RESET resetDark NOTIFY darkChanged FINAL)
    //! \brief The primary accent color for the application.
    Q_PROPERTY(QVariant primaryColor READ primaryColor WRITE setPrimaryColor RESET resetPrimaryColor
                   NOTIFY primaryColorChanged FINAL)
    QML_NAMED_ELEMENT(SmoothUI)
    QML_UNCREATABLE("")
protected:
    void attachedParentChange(QQuickAttachedPropertyPropagator *newParent,
                              QQuickAttachedPropertyPropagator *oldParent) override;

public:
    enum DarkMode : int { Light = 0x0000, Dark = 0x0001, System = 0x0002 };
    Q_DECLARE_FLAGS(DarkModes, DarkMode)
    Q_FLAG(DarkModes)
    explicit SmoothUI(QObject *parent = nullptr);

    //! \brief Emitted when the dark mode setting changes.
    Q_SIGNAL void darkChanged();
    void setDark(const bool &val);
    bool dark() const;
    void resetDark();
    void inheritDark(const bool &val);
    void propagateDark();

    //! \brief Emitted when the primary accent color changes.
    Q_SIGNAL void primaryColorChanged();
    void setPrimaryColor(const QVariant &val);
    QVariant primaryColor() const;
    void resetPrimaryColor();
    void inheritPrimaryColor(const QVariant &val);
    void propagatePrimaryColor();

    // The host may observe the original component's event on the GUI thread.
    using ComponentEventReporter = std::function<void(QObject*, const QString&)>;
    static void setComponentEventReporter(ComponentEventReporter reporter);
    Q_INVOKABLE void reportComponentEvent(const QString& event);
    Q_INVOKABLE void reportComponentOpened(const QString& event);
    Q_INVOKABLE void reportComponentClosed();
    Q_INVOKABLE void reportDialogOpened(QWindow* owner);

    static SmoothUI *qmlAttachedProperties(QObject *object);
    static GlobalConfig *config;

private:
    void finishComponentLifecycle(QObject* component);

    QMetaObject::Connection m_componentLifetime;
    bool m_componentOpened = false;
    bool m_dark;
    bool m_explicitDark = false;
    QVariant m_primaryColor;
    bool m_explicitPrimaryColor = false;
};

QML_DECLARE_TYPEINFO(SmoothUI, QML_HAS_ATTACHED_PROPERTIES)

class AnimationEventBinding : public QObject
{
    Q_OBJECT
    QML_ELEMENT

public:
    Q_INVOKABLE void report(QObject* animation, bool running);

private Q_SLOTS:
    void invalidateOwner();

private:
    void bindOwner(QObject* animation);

    QPointer<SmoothUI> m_owner;
    QMetaObject::Connection m_targetDestroyed;
    QByteArray m_nativeType;
    bool m_watchingTarget = false;
    bool m_targetInvalidated = false;
};
