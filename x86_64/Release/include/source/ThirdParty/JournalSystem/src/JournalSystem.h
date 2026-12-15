#ifndef JOURNALSYSTEM_H
#define JOURNALSYSTEM_H

#include "JournalEntry.h"
#include "JournalSystem_global.h"

#include <QByteArray>
#include <QElapsedTimer>
#include <QGuiApplication>
#include <QImage>
#include <QJsonArray>
#include <QJsonObject>
#include <QJsonValue>
#include <QList>
#include <QPointer>
#include <QRect>
#include <QTimer>
#include <QVariantMap>
#include <QWindow>

#include <functional>
#include <memory>

class QQuickWindow;
class QQuickItem;
class Server;

// Application-side Journal service. It records and dispatches input, invokes
// existing Actions, and shares its script engine between file replay and RPC.
class JOURNALSYSTEM_EXPORT JournalSystem final : public QObject {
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
    using ReplayPreparationHandler = std::function<bool(const QString&, QString&)>;
    using FileReplayFinished = std::function<void(const QJsonObject&)>;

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
    void setReplayPreparationHandler(ReplayPreparationHandler handler);
    void setStartupReplayId(const QString& replayId);
    bool startFileReplay(const QString& path, const QString& output, const QJsonObject& windowProfile,
                         FileReplayFinished finished, QString& error, const QString& startupError = {});
    void cancelFileReplay();

    bool isRecording() const { return m_recording; }
    bool isReplaying() const { return m_replayActive; }
    void startRecording(bool captureSignals = false);
    QString signalCaptureId() const;
    void reportSignal(const QString& name);
    void reportEvent(const QString& source, const QString& event);
    void reportEvent(const QString& source, const QString& event, bool requireScriptDeclaration);
    QJsonArray stopRecording();
    bool executeEntry(const JournalEntry& entry, QString* error = nullptr);

signals:
    void listeningChanged();
    void recordingChanged();
    void signalCaptureStarted();
    void replayScriptStarted();
    void replayingChanged();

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
        QJsonObject remainingCounts;
    };
    struct FileReplay {
        QString path;
        QString output;
        QByteArray sha256;
        FileReplayFinished finished;
        bool cancelRequested{false};
        bool ownsWindow{false};
    };
    void updateFileReplay();
    void finishFileReplay(const QString& error = {});
    void verifyFileCheckpoint(const ScriptStep& step, QJsonObject& result);
    bool startScript(const QString& source, bool validate, bool manual, bool captureSignals,
                     const QString& sourceDirectory, QString& error);
    bool continueScript(const QJsonObject& params, QString& error);
    void clearScript();
    static bool validSignalName(const QString& name);
    QJsonObject scriptStatus(qsizetype after = 0) const;
    ScriptSignalMatch matchScriptSignals(const QJsonArray& expected) const;
    void consumeScriptSignals(const ScriptSignalMatch& match);
    QJsonObject scriptSignalGroup(const ScriptStep* step, const ScriptSignalMatch& match,
                                  bool terminal) const;
    QJsonObject scriptWaitingSignalGroup() const;
    bool executeScriptStep(const ScriptStep& step, QJsonObject& result, QString& error);
    void failScript(const QString& error, const QJsonObject& group = {});
    QQuickWindow* resolveWindow(const QJsonObject& descriptor) const;
    bool prepareSessionWindow(const QJsonObject& params, QString& error);
    void restoreSessionWindow();
    QQuickItem* resolveInputTarget(const QJsonObject& payload, QString* error,
                                  bool* missing = nullptr) const;
    bool dispatchInput(const JournalEntry& entry, QString* error);
    bool dispatchAction(const JournalEntry& entry, QString* error);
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
    QString m_dbSerializationFormat;
    ReplayPreparationHandler m_replayPreparationHandler;
    QString m_startupReplayId;
    QString m_pendingReplayId;
    QString m_activeReplayId;
    QString m_failedReplayId;
    QString m_replayPreparationError;
    bool m_recording{false};
    QString m_recordingId;
    bool m_recordSignals{false};
    QJsonArray m_recordedSignals;
    QString m_replaySignalCaptureId;
    QList<ScriptStep> m_scriptSteps;
    QJsonArray m_scriptTail;
    QJsonArray m_observedSignals;
    QList<PendingScriptSignal> m_pendingScriptSignals;
    QJsonArray m_scriptGroups;
    QJsonArray m_scriptResults;
    QJsonArray m_scriptReviewIssues;
    QTimer m_scriptTimer;
    std::unique_ptr<FileReplay> m_fileReplay;
    QElapsedTimer m_scriptClock;
    QString m_scriptSourceDirectory;
    QString m_scriptStatus;
    QString m_scriptError;
    qsizetype m_scriptIndex{0};
    qint64 m_scriptDue{0};
    qint64 m_tailMatchedSince{-1};
    qint64 m_validationStartedMs{0};
    bool m_scriptValidate{true};
    bool m_scriptManual{false};
    bool m_scriptHasSignals{false};
    bool m_scriptCaptureSignals{false};
    bool m_dispatchingScriptStep{false};
    bool m_replayActive{false};
    bool m_sendingSyntheticInput{false};
    bool m_recordMouseMoves{true};
    qint64 m_sequence{0};
    QElapsedTimer m_recordingClock;
    QList<JournalEntry> m_entries;
    QString m_recordingsPath;
    QString m_playbacksPath;
    QPointer<QQuickWindow> m_sessionWindow;
    QRect m_savedWindowGeometry;
    QSize m_savedMinimumSize;
    QSize m_savedMaximumSize;
    QWindow::Visibility m_savedWindowVisibility{QWindow::Windowed};
};

#endif // JOURNALSYSTEM_H
