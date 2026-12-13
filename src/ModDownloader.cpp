#include "ModDownloader.hpp"
#include "Logger.hpp"

#if __has_include(<QDesktopServices>)
#include <QDesktopServices>
#endif
#include <QDir>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkRequest>
#include <QProcess>
#include <QStandardPaths>
#include <QUrl>
#include <QUuid>
#include <QVariantMap>

namespace acbo {

namespace {

bool isCarRootFolder(const std::filesystem::path& dir, std::error_code& ec) {
    if (std::filesystem::exists(dir / "ui" / "ui_car.json", ec) && !ec) return true;
    if (std::filesystem::exists(dir / "data.acd", ec) && !ec) return true;
    if (std::filesystem::exists(dir / "data" / "car.ini", ec) && !ec) return true;
    return false;
}

bool isArchiveExtension(const QString& name) {
    const QString lower = name.toLower();
    return lower.endsWith(".zip") || lower.endsWith(".7z") || lower.endsWith(".rar");
}

QString formatBytes(qint64 bytes) {
    if (bytes <= 0) return "";
    if (bytes < 1024 * 1024) return QString::number(bytes / 1024) + " KB";
    return QString::number(static_cast<double>(bytes) / (1024.0 * 1024.0), 'f', 1) + " MB";
}

QString findSevenZipExecutable() {
    static const QStringList candidates = {
        "C:/Program Files/7-Zip/7z.exe",
        "C:/Program Files (x86)/7-Zip/7z.exe"
    };
    for (const auto& path : candidates) {
        if (QFileInfo::exists(path)) return path;
    }
    const QString inPath = QStandardPaths::findExecutable("7z");
    return inPath;
}

} // namespace

ModDownloader::ModDownloader(QObject* parent)
    : QObject(parent),
      m_nam(new QNetworkAccessManager(this)) {
}

ModDownloader::~ModDownloader() {
    cancel();
}

QVariantList ModDownloader::communitySources() const {
    QVariantList list;
    auto add = [&](const QString& name, const QString& desc, const QString& url) {
        QVariantMap m;
        m["name"] = name;
        m["description"] = desc;
        m["url"] = url;
        list.append(m);
    };

    add("OverTake.gg (RaceDepartment)", "Largest community repository for AC car mods and tracks", "https://www.overtake.gg/downloads/categories/ac-cars.6/");
    add("AssettoWorld", "Searchable catalog of Assetto Corsa street & race car mods", "https://www.assettoworld.com/cars");
    add("AssettoLab", "Curated high-quality Assetto Corsa car mods", "https://www.assettolab.cc/");
    add("VRC Modding Team", "High-detail formula and prototype mods", "https://www.virtual-racing-cars.com/");
    add("Race Sim Studio", "GT, Formula, and endurance car packs", "https://racesimstudio.com/");
    return list;
}

void ModDownloader::setBusy(bool busy) {
    if (m_isBusy != busy) {
        m_isBusy = busy;
        emit stateChanged();
    }
}

void ModDownloader::setProgress(double value) {
    if (std::abs(m_progress - value) > 0.001) {
        m_progress = value;
        emit progressChanged();
    }
}

void ModDownloader::setStatus(const QString& text) {
    if (m_statusText != text) {
        m_statusText = text;
        emit statusChanged();
    }
}

void ModDownloader::cancel() {
    m_cancelRequested = true;
    if (m_activeReply) {
        m_activeReply->abort();
    }
    if (m_feedReply) {
        m_feedReply->abort();
    }
}

void ModDownloader::openExternalSource(const QString& urlString) {
#if __has_include(<QDesktopServices>)
    const QUrl url(urlString.trimmed());
    if (url.isValid() && (url.scheme() == "https" || url.scheme() == "http")) {
        QDesktopServices::openUrl(url);
    }
#else
    Q_UNUSED(urlString);
#endif
}

std::vector<std::filesystem::path> ModDownloader::findCarFolders(const std::filesystem::path& extractedRoot) {
    std::vector<std::filesystem::path> found;
    std::error_code ec;
    if (!std::filesystem::exists(extractedRoot, ec) || !std::filesystem::is_directory(extractedRoot, ec)) {
        return found;
    }

    if (isCarRootFolder(extractedRoot, ec)) {
        found.push_back(extractedRoot);
        return found;
    }

    // BFS/recursive walk skipping inside already-matched car folders
    std::vector<std::filesystem::path> stack = { extractedRoot };
    while (!stack.empty()) {
        std::filesystem::path current = std::move(stack.back());
        stack.pop_back();

        for (const auto& entry : std::filesystem::directory_iterator(current, ec)) {
            if (ec) break;
            if (!entry.is_directory(ec)) continue;

            const auto& sub = entry.path();
            if (isCarRootFolder(sub, ec)) {
                found.push_back(sub);
            } else {
                stack.push_back(sub);
            }
        }
    }
    return found;
}

bool ModDownloader::extractArchive(const std::filesystem::path& archivePath, const std::filesystem::path& destDir, QString& outError) {
    std::error_code ec;
    std::filesystem::create_directories(destDir, ec);
    if (ec) {
        outError = "Could not create extraction directory.";
        return false;
    }

    const QString archiveQ = QString::fromStdWString(archivePath.wstring());
    const QString destQ = QString::fromStdWString(destDir.wstring());
    const QString lower = archiveQ.toLower();

    // Prefer 7-Zip if installed (handles .zip, .7z, .rar cleanly)
    const QString sevenZip = findSevenZipExecutable();
    if (!sevenZip.isEmpty()) {
        QProcess proc;
        proc.start(sevenZip, {"x", archiveQ, "-o" + destQ, "-y"});
        if (proc.waitForFinished(120000) && proc.exitCode() == 0) {
            return true;
        }
    }

    // Windows built-in tar.exe (supports .zip, .tar, .tar.gz; some .7z/.rar via libarchive)
    QProcess tarProc;
    tarProc.start("tar.exe", {"-xf", archiveQ, "-C", destQ});
    if (tarProc.waitForFinished(120000) && tarProc.exitCode() == 0) {
        return true;
    }

    // PowerShell Expand-Archive fallback for .zip
    if (lower.endsWith(".zip")) {
        QProcess ps;
        const QString script = QString("Expand-Archive -LiteralPath '%1' -DestinationPath '%2' -Force")
            .arg(QString(archiveQ).replace("'", "''"), QString(destQ).replace("'", "''"));
        ps.start("powershell.exe", {"-NoProfile", "-Command", script});
        if (ps.waitForFinished(120000) && ps.exitCode() == 0) {
            return true;
        }
    }

    outError = (lower.endsWith(".rar") || lower.endsWith(".7z"))
        ? "Extraction failed. Install 7-Zip to extract .7z/.rar archives."
        : "Failed to extract archive.";
    return false;
}

void ModDownloader::finishArchiveInstall(const std::filesystem::path& archivePath, bool deleteArchiveAfter) {
    setStatus("Extracting archive...");
    setProgress(0.85);

    const QString tempRoot = QStandardPaths::writableLocation(QStandardPaths::TempLocation);
    const std::filesystem::path extractDir = std::filesystem::path(tempRoot.toStdWString()) /
        (L"acbo_extract_" + QUuid::createUuid().toString(QUuid::Id128).toStdWString());

    QString extractErr;
    if (!extractArchive(archivePath, extractDir, extractErr)) {
        std::error_code ec;
        std::filesystem::remove_all(extractDir, ec);
        if (deleteArchiveAfter) std::filesystem::remove(archivePath, ec);
        setBusy(false);
        emit installFailed(extractErr);
        return;
    }

    setStatus("Installing car mods...");
    const auto carFolders = findCarFolders(extractDir);
    if (carFolders.empty()) {
        std::error_code ec;
        std::filesystem::remove_all(extractDir, ec);
        if (deleteArchiveAfter) std::filesystem::remove(archivePath, ec);
        setBusy(false);
        emit installFailed("No Assetto Corsa car folders (ui_car.json / data.acd) found in archive.");
        return;
    }

    const std::filesystem::path targetRoot(m_targetCarsDir.toStdWString());
    std::error_code ec;
    std::filesystem::create_directories(targetRoot, ec);

    int installed = 0;
    QStringList installedNames;
    for (const auto& carDir : carFolders) {
        const std::filesystem::path folderName = carDir.filename();
        const std::filesystem::path destCar = targetRoot / folderName;
        std::filesystem::copy(
            carDir, destCar,
            std::filesystem::copy_options::recursive | std::filesystem::copy_options::overwrite_existing,
            ec);
        if (!ec) {
            installed++;
            installedNames.append(QString::fromStdWString(folderName.wstring()));
        } else {
            LOG_WARN("Failed copying mod folder: " + ec.message());
            ec.clear();
        }
    }

    std::filesystem::remove_all(extractDir, ec);
    if (deleteArchiveAfter) {
        std::filesystem::remove(archivePath, ec);
    }

    setProgress(1.0);
    setBusy(false);

    if (installed > 0) {
        const QString summary = QString("Installed %1 car mod(s): %2").arg(installed).arg(installedNames.join(", "));
        setStatus(summary);
        emit installCompleted(installed, summary);
    } else {
        emit installFailed("Could not copy extracted car folders to target directory.");
    }
}

void ModDownloader::installFromLocalArchive(const QString& archivePath, const QString& targetCarsDir) {
    if (m_isBusy) return;

    QString cleanArchive = archivePath;
    if (cleanArchive.startsWith("file:///")) {
        cleanArchive = QUrl(cleanArchive).toLocalFile();
    }

    if (cleanArchive.trimmed().isEmpty() || !QFileInfo::exists(cleanArchive)) {
        emit installFailed("Selected archive file does not exist.");
        return;
    }
    if (targetCarsDir.trimmed().isEmpty()) {
        emit installFailed("Select a valid Assetto Corsa content/cars folder first.");
        return;
    }

    m_targetCarsDir = targetCarsDir.trimmed();
    m_cancelRequested = false;
    setBusy(true);
    setProgress(0.2);

    finishArchiveInstall(std::filesystem::path(cleanArchive.toStdWString()), false);
}

void ModDownloader::downloadAndInstallFromUrl(const QString& urlString, const QString& targetCarsDir) {
    if (m_isBusy) return;

    const QUrl url(urlString.trimmed());
    if (!url.isValid() || (url.scheme() != "https" && url.scheme() != "http")) {
        emit installFailed("Enter a valid http:// or https:// download URL.");
        return;
    }
    if (targetCarsDir.trimmed().isEmpty()) {
        emit installFailed("Select a valid Assetto Corsa content/cars folder first.");
        return;
    }

    m_targetCarsDir = targetCarsDir.trimmed();
    m_cancelRequested = false;
    setBusy(true);
    setProgress(0.0);
    setStatus("Connecting...");

    QString fileName = QFileInfo(url.path()).fileName();
    if (!isArchiveExtension(fileName)) {
        fileName = "ac_mod_download.zip";
    }

    const QString tempRoot = QStandardPaths::writableLocation(QStandardPaths::TempLocation);
    m_tempArchivePath = tempRoot + "/acbo_dl_" + QUuid::createUuid().toString(QUuid::Id128) + "_" + fileName;

    m_downloadFile = new QFile(m_tempArchivePath, this);
    if (!m_downloadFile->open(QIODevice::WriteOnly)) {
        m_downloadFile->deleteLater();
        m_downloadFile = nullptr;
        setBusy(false);
        emit installFailed("Could not create temporary download file.");
        return;
    }

    QNetworkRequest req(url);
    req.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);
    req.setRawHeader("User-Agent", "ACModOrganizer/1.1");

    m_activeReply = m_nam->get(req);

    connect(m_activeReply, &QNetworkReply::readyRead, this, [this]() {
        if (m_downloadFile && m_activeReply) {
            m_downloadFile->write(m_activeReply->readAll());
        }
    });

    connect(m_activeReply, &QNetworkReply::downloadProgress, this, [this](qint64 received, qint64 total) {
        if (total > 0) {
            setProgress(0.8 * (static_cast<double>(received) / static_cast<double>(total)));
            setStatus(QString("Downloading %1 / %2").arg(formatBytes(received), formatBytes(total)));
        } else {
            setStatus(QString("Downloading %1...").arg(formatBytes(received)));
        }
    });

    connect(m_activeReply, &QNetworkReply::finished, this, [this]() {
        QNetworkReply* reply = m_activeReply;
        m_activeReply = nullptr;

        if (m_downloadFile) {
            if (reply && reply->bytesAvailable() > 0) {
                m_downloadFile->write(reply->readAll());
            }
            m_downloadFile->close();
            m_downloadFile->deleteLater();
            m_downloadFile = nullptr;
        }

        const bool canceled = m_cancelRequested;
        const QNetworkReply::NetworkError err = reply ? reply->error() : QNetworkReply::UnknownNetworkError;
        const QString errStr = reply ? reply->errorString() : "Unknown error";
        if (reply) reply->deleteLater();

        if (canceled) {
            std::error_code ec;
            std::filesystem::remove(std::filesystem::path(m_tempArchivePath.toStdWString()), ec);
            setBusy(false);
            setStatus("Download canceled");
            return;
        }

        if (err != QNetworkReply::NoError) {
            std::error_code ec;
            std::filesystem::remove(std::filesystem::path(m_tempArchivePath.toStdWString()), ec);
            setBusy(false);
            emit installFailed("Download failed: " + errStr);
            return;
        }

        finishArchiveInstall(std::filesystem::path(m_tempArchivePath.toStdWString()), true);
    });
}

void ModDownloader::fetchGitHubReleases(const QString& ownerRepo) {
    QString clean = ownerRepo.trimmed();
    // Allow pasting full https://github.com/owner/repo URL
    if (clean.startsWith("https://github.com/")) {
        clean = clean.mid(19);
    } else if (clean.startsWith("http://github.com/")) {
        clean = clean.mid(18);
    }
    while (clean.endsWith('/')) clean.chop(1);

    const QStringList parts = clean.split('/');
    if (parts.size() < 2 || parts[0].isEmpty() || parts[1].isEmpty()) {
        emit installFailed("Enter a GitHub repository in 'owner/repo' format.");
        return;
    }

    if (m_feedReply) {
        m_feedReply->abort();
    }

    m_isFetchingFeed = true;
    emit feedStateChanged();

    const QUrl apiUrl(QString("https://api.github.com/repos/%1/%2/releases?per_page=15").arg(parts[0], parts[1]));
    QNetworkRequest req(apiUrl);
    req.setRawHeader("User-Agent", "ACModOrganizer/1.1");
    req.setRawHeader("Accept", "application/vnd.github+json");

    m_feedReply = m_nam->get(req);
    connect(m_feedReply, &QNetworkReply::finished, this, [this, repoSlug = parts[0] + "/" + parts[1]]() {
        QNetworkReply* reply = m_feedReply;
        m_feedReply = nullptr;
        m_isFetchingFeed = false;
        emit feedStateChanged();

        if (!reply) return;
        const QByteArray payload = reply->readAll();
        const auto err = reply->error();
        const QString errStr = reply->errorString();
        reply->deleteLater();

        if (err != QNetworkReply::NoError) {
            emit installFailed("GitHub fetch failed: " + errStr);
            return;
        }

        const QJsonDocument doc = QJsonDocument::fromJson(payload);
        if (!doc.isArray()) {
            emit installFailed("Unexpected GitHub API response.");
            return;
        }

        QVariantList mods;
        const QJsonArray releases = doc.array();
        for (const auto& relVal : releases) {
            const QJsonObject rel = relVal.toObject();
            const QString tag = rel["tag_name"].toString();
            const QString relName = rel["name"].toString().isEmpty() ? tag : rel["name"].toString();
            const QJsonArray assets = rel["assets"].toArray();

            for (const auto& assetVal : assets) {
                const QJsonObject asset = assetVal.toObject();
                const QString assetName = asset["name"].toString();
                if (!isArchiveExtension(assetName)) continue;

                QVariantMap item;
                item["name"] = assetName;
                item["releaseTitle"] = relName;
                item["version"] = tag;
                item["source"] = repoSlug;
                item["sizeText"] = formatBytes(static_cast<qint64>(asset["size"].toDouble()));
                item["downloadUrl"] = asset["browser_download_url"].toString();
                mods.append(item);
            }
        }

        m_fetchedMods = mods;
        emit fetchedModsChanged();
        emit feedFetched();
    });
}

} // namespace acbo
