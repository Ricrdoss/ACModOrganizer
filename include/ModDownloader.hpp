#pragma once

#include <QObject>
#include <QString>
#include <QVariantList>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QFile>
#include <filesystem>
#include <vector>

namespace acbo {

class ModDownloader : public QObject {
    Q_OBJECT

    Q_PROPERTY(bool isBusy READ isBusy NOTIFY stateChanged)
    Q_PROPERTY(bool isFetchingFeed READ isFetchingFeed NOTIFY feedStateChanged)
    Q_PROPERTY(double progress READ progress NOTIFY progressChanged)
    Q_PROPERTY(QString statusText READ statusText NOTIFY statusChanged)
    Q_PROPERTY(QVariantList fetchedMods READ fetchedMods NOTIFY fetchedModsChanged)
    Q_PROPERTY(QVariantList communitySources READ communitySources CONSTANT)

public:
    explicit ModDownloader(QObject* parent = nullptr);
    ~ModDownloader() override;

    [[nodiscard]] bool isBusy() const { return m_isBusy; }
    [[nodiscard]] bool isFetchingFeed() const { return m_isFetchingFeed; }
    [[nodiscard]] double progress() const { return m_progress; }
    [[nodiscard]] QString statusText() const { return m_statusText; }
    [[nodiscard]] QVariantList fetchedMods() const { return m_fetchedMods; }
    [[nodiscard]] QVariantList communitySources() const;

    Q_INVOKABLE void downloadAndInstallFromUrl(const QString& urlString, const QString& targetCarsDir);
    Q_INVOKABLE void installFromLocalArchive(const QString& archivePath, const QString& targetCarsDir);
    Q_INVOKABLE void fetchGitHubReleases(const QString& ownerRepo);
    Q_INVOKABLE void openExternalSource(const QString& urlString);
    Q_INVOKABLE void cancel();

    // Pure helper exposed for testing: detects AC car root folders inside an extracted directory
    [[nodiscard]] static std::vector<std::filesystem::path> findCarFolders(const std::filesystem::path& extractedRoot);

signals:
    void stateChanged();
    void feedStateChanged();
    void progressChanged();
    void statusChanged();
    void fetchedModsChanged();
    void feedFetched();
    void installCompleted(int installedCount, const QString& summary);
    void installFailed(const QString& errorMessage);

private:
    QNetworkAccessManager* m_nam{nullptr};
    QNetworkReply* m_activeReply{nullptr};
    QNetworkReply* m_feedReply{nullptr};
    QFile* m_downloadFile{nullptr};

    bool m_isBusy{false};
    bool m_isFetchingFeed{false};
    bool m_cancelRequested{false};
    double m_progress{0.0};
    QString m_statusText;
    QString m_targetCarsDir;
    QString m_tempArchivePath;
    QVariantList m_fetchedMods;

    void setBusy(bool busy);
    void setProgress(double value);
    void setStatus(const QString& text);
    bool extractArchive(const std::filesystem::path& archivePath, const std::filesystem::path& destDir, QString& outError);
    void finishArchiveInstall(const std::filesystem::path& archivePath, bool deleteArchiveAfter);
};

} // namespace acbo
