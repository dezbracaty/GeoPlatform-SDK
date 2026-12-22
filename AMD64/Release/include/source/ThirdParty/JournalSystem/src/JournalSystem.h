#ifndef JOURNALSYSTEM_H
#define JOURNALSYSTEM_H

#include "JournalEntry.h"
#include "JournalSystem_global.h"

#include <QAbstractNativeEventFilter>
#include <QByteArray>
#include <QElapsedTimer>
#include <QGuiApplication>
#include <QHash>
#include <QImage>
#include <QJsonArray>
#include <QJsonObject>
#include <QJsonValue>
#include <QList>
#include <QPointer>
#include <QStringList>
#include <QTimer>
#include <QVariantMap>
#include <QWindow>

#include <functional>
#include <memory>

class QQuickWindow;
class QKeyEvent;
class QQuickItem;
class Server;

// Application-side Journal service. It records and dispatches input, invokes
// existing Actions, and shares its script engine between file replay and RPC.
class JOURNALSYSTEM_EXPORT JournalSystem final : public QObject, private QAbstractNativeEventFilter {
    Q_OBJECT
    Q_PROPERTY(quint16 serverPort READ serverPort NOTIFY listeningChanged)
    Q_PROPERTY(QString listenError READ listenError NOTIFY listeningChanged)
    Q_PROPERTY(bool recording READ isRecording NOTIFY recordingChanged)
    Q_PROPERTY(bool replaying READ isReplaying NOTIFY replayingChanged)

public:
    using ActionInvoker = std::function<bool(
        const QString&, const QVariantMap&, const QString& sourceDirectory, QString&)>;
    using DbStateProvider = std::function<bool(
        const QString&, QByteArray&, QString&)>;
    using ScreenshotProvider = std::function<QImage()>;
    using FileReplayFinished = std::function<void(const QJsonObject&)>;
    using MainWindowProvider = std::function<QQuickWindow*()>;
    using ApplyWindowSize = std::function<bool(QSize, QString&)>;
    using RenderFrameRequester = std::function<bool(
        QObject* lifetime, std::function<void(const QString&)> completion, QString& error)>;

    explicit JournalSystem(QGuiApplication* app);
    ~JournalSystem() override;

    QString version() const;
    int init(quint16 port = 9999);
    quint16 serverPort() const;
    QString listenError() const;
    void setActionInvoker(ActionInvoker invoker);
    void setDbStateProvider(QString serializationFormat,
                            DbStateProvider provider);
    void setScreenshotProvider(ScreenshotProvider provider);
    void setMainWindowHandlers(MainWindowProvider provider, ApplyWindowSize applySize);
    void setRenderFrameRequester(RenderFrameRequester requester) {
        m_renderFrameRequester = std::move(requester);
    }
    void setStartupReplayId(const QString& replayId);
    bool startFileReplay(const QString& path, const QString& output,
                         FileReplayFinished finished, QString& error, const QString& startupError = {});
    bool startFileReplay(const QString& path, const QString& output,
                         FileReplayFinished finished, QString& error, const QString& startupError, bool tutorial);
    struct ReplayCue {
        QQuickWindow* window;
        QQuickItem* target;
        QPointF point;
        QEvent::Type type;
        quint64 token;
    };
    enum class CueState { Waiting, Presented, Unavailable };
    void setTutorialPresentation(std::function<CueState(const ReplayCue&)> show, std::function<void()> clear) {
        m_showCue = std::move(show);
        m_clearCue = std::move(clear);
    }
    void cancelFileReplay();

    // The application registers exactly one independent control window. It is
    // never a recording or replay target, even when temporarily hidden.
    bool registerReplayControlWindow(QQuickWindow* window);
    void setReplayControlPreparer(std::function<bool(QString&)> prepare) { m_prepareReplayControl = std::move(prepare); }
    Q_INVOKABLE QVariantMap replayControlState() const;
    Q_INVOKABLE void toggleReplayPause();
    Q_INVOKABLE void stepReplay();
    Q_INVOKABLE void terminateReplay();

    bool isRecording() const { return m_recording; }
    bool isReplaying() const { return m_replayActive; }
    void setTutorialInputBlocked(bool blocked) { m_tutorialInputBlocked = blocked; }
    bool startRecording(QString* error = nullptr);
    void reportSignal(const QString& name);
    void reportEvent(const QString& source, const QString& event);
    QJsonArray stopRecording();
    bool executeEntry(const JournalEntry& entry, QString* error = nullptr);

signals:
    void listeningChanged();
    void recordingChanged();
    void replayingChanged();
    void replayControlChanged();
    void replayControlActivationRequested();

protected:
    bool eventFilter(QObject* watched, QEvent* event) override;

private slots:
    void processRequest(const QByteArray& frame);
    void runScriptStep();

private:
    struct ScriptStep {
        QString kind;
        qint64 atMs{0};
        JournalEntry entry;
        QJsonObject payload;
        QJsonArray expected;
    };
    struct PendingScriptSignal {
        QString name;
        qsizetype arrivalGroup;
        qint64 elapsedMs;
    };
    struct ScriptSignalMatch {
        QList<qsizetype> matchedIndices;
        QJsonObject missing;
        QJsonObject runningAnimations;
        QJsonObject remainingCounts;
    };
    struct FileReplay {
        QString path;
        QString output;
        QByteArray sha256;
        FileReplayFinished finished;
        bool active{false};
        bool tutorial{false};
    };
    void updateFileReplay();
    void finishFileReplay(const QString& error = {});
    void verifyFileCheckpoint(const ScriptStep& step, QJsonObject& result);
    bool startScript(const QString& source, bool manual, bool captureSignals,
                     const QString& sourceDirectory, QString& error);
    bool continueScript(const QJsonObject& params, QString& error);
    void clearScript();
    qint64 scriptElapsed() const;
    bool controlActive() const;
    void markHumanControl(const QString& operation, const QString& source = QStringLiteral("local Journal control window"));
    void enterControlPause();
    void leaveControlPause();
    bool applyControlBoundary();
    void cancelFileReplay(const QString& source);
    void requestScriptCancellation(const QString& source);
    bool isControlReceiver(QObject* receiver) const;
    QString processSignalError() const;
    bool takeProcessSignals(QStringList& prefix, QString& error);
    static QJsonObject windowInfo(const QQuickWindow* window);
    static bool validSignalName(const QString& name);
    QJsonObject scriptStatus(qsizetype after = 0) const;
    bool trackScriptAnimation(const QString& name);
    ScriptSignalMatch matchScriptSignals(const QJsonArray& expected) const;
    void consumeScriptSignals(const ScriptSignalMatch& match);
    QJsonObject scriptSignalGroup(const ScriptStep* step, const ScriptSignalMatch& match,
                                  bool terminal) const;
    QJsonObject scriptWaitingSignalGroup() const;
    bool executeScriptStep(const ScriptStep& step, QJsonObject& result, QString& error);
    void failScript(const QString& error, const QJsonObject& group = {});
    QQuickWindow* resolveWindow(const QJsonObject& descriptor) const;
    QQuickItem* resolveInputTarget(const QJsonObject& payload, QString* error,
                                  bool* missing = nullptr) const;
    struct ResolvedInput {
        QQuickItem* target{};
        QQuickWindow* window{};
        QPointF local, scene, global;
    };
    bool resolveInput(const JournalEntry& entry, ResolvedInput& input, QString* error);
    bool waitForTutorialCue(const JournalEntry& entry);
    void releaseTutorialHold(bool clear);
    std::function<CueState(const ReplayCue&)> m_showCue;
    std::function<void()> m_clearCue;
    quint64 m_cueToken{0};
    qint64 m_cueHold{-1};
    qint64 m_cuePaused{0};
    qint64 m_cueBudget{0};
    bool m_cuePending{false};
    bool dispatchInput(const JournalEntry& entry, QString* error);
    bool dispatchAction(const JournalEntry& entry, QString* error);
    bool deliverWindowKey(QQuickWindow* window, QKeyEvent& event);
    bool nativeEventFilter(const QByteArray& type, void* message, qintptr* result) override;
    QQuickWindow* nativeKeyRecordingWindow() const;
    void appendNativeKey(QQuickWindow* window, QKeyEvent& key, bool inputMethodHandled = false);
    bool mergePhysicalKey(QQuickWindow* window, QKeyEvent* event);
    bool appendPhysicalInput(QObject* watched, QEvent* event);
    QJsonObject recordingStamp();
    QJsonArray recordedEntries() const;
    void sendResponse(const QJsonValue& requestId,
                      bool success,
                      const QJsonObject& result = {},
                      const QString& error = {});

    static constexpr auto Version = "2.1.0";
    QGuiApplication* m_app{nullptr};
    Server* m_server{nullptr};
    ActionInvoker m_actionInvoker;
    DbStateProvider m_dbStateProvider;
    ScreenshotProvider m_screenshotProvider;
    MainWindowProvider m_mainWindow;
    ApplyWindowSize m_applyWindowSize;
    RenderFrameRequester m_renderFrameRequester;
    // Lifetime of the single explicit presentation request for the current group.
    std::unique_ptr<QObject> m_scriptRenderFrameWait;
    bool m_scriptRenderFrameCompleted{false};
    QJsonObject m_scriptActualWindow;
    QString m_dbSerializationFormat;
    QString m_startupReplayId;
    QString m_activeReplayId;
    bool m_recording{false};
    QPointer<QQuickWindow> m_recordingWindow;
    QSize m_recordedWindowSize;
    bool m_recordingWindowChanged{false};
    QString m_recordingId;
    QJsonArray m_recordedSignals;
    QStringList m_processSignals;
    bool m_processSignalsTaken{false};
    bool m_processSignalsOverflowed{false};
    QList<ScriptStep> m_scriptSteps;
    QJsonArray m_scriptTail;
    bool m_scriptExpectsRenderDbRefresh = false;
    QJsonArray m_observedSignals;
    QJsonObject m_captureMissingCloses;
    QHash<QString, int> m_scriptAnimationStops;
    QList<PendingScriptSignal> m_pendingScriptSignals;
    QJsonArray m_scriptGroups;
    QJsonArray m_scriptResults;
    QJsonArray m_scriptReviewIssues;
    QTimer m_scriptTimer;
    std::unique_ptr<FileReplay> m_fileReplay;
    QElapsedTimer m_scriptClock;
    QPointer<QQuickWindow> m_replayControlWindow;
    bool m_controlPointerPressed{false};
    QPointF m_controlPointerOrigin;
    qint64 m_controlPauseStarted{-1};
    qint64 m_controlPausedMs{0};
    bool m_controlPauseRequested{false};
    bool m_controlStepRequested{false};
    QString m_cancelSource;
    bool m_humanIntervened{false};
    std::function<bool(QString&)> m_prepareReplayControl;
    bool m_preparingScript{false};
    QString m_controlWindowError;
    QString m_scriptSourceDirectory;
    QString m_scriptStatus;
    QString m_scriptError;
    qsizetype m_scriptIndex{0};
    qint64 m_scriptDue{0};
    qint64 m_signalWaitStarted{-1};
    qint64 m_tailMatchedSince{-1};
    qint64 m_validationStartedMs{0};
    bool m_scriptManual{false};
    bool m_scriptCaptureSignals{false};
    bool m_dispatchingScriptStep{false};
    bool m_replayActive{false};
    bool m_tutorialInputBlocked{false};
    bool m_sendingSyntheticInput{false};
    const QEvent* m_replayedKeyboardEvent{nullptr};
    bool m_recordMouseMoves{true};
    qint64 m_sequence{0};
    QElapsedTimer m_recordingClock;
    QList<JournalEntry> m_entries;
    struct PhysicalKeyRecord {
        qsizetype index;
        quint64 timestamp;
        QEvent::Type type;
    };
    QHash<quint64, QList<PhysicalKeyRecord>> m_physicalKeys;
    QPointer<QQuickWindow> m_lastPhysicalKeyWindow;
    qsizetype m_lastPhysicalPress{-1};
    QString m_recordingsPath;
    QString m_playbacksPath;
};

#endif // JOURNALSYSTEM_H
