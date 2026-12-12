#include "ScannerEngine.hpp"
#include "JsonWriter.hpp"
#include "Logger.hpp"
#include <QtConcurrent/QtConcurrent>
#include <nlohmann/json.hpp>
#include <filesystem>
#include <fstream>
#include <regex>
#include <thread>
#include <atomic>

namespace acbo {

using json = nlohmann::json;

namespace {

// Safely converts std::filesystem::path to UTF-8 std::string on Windows without throwing code-page exceptions
inline std::string pathToUtf8(const std::filesystem::path& p) {
    return QString::fromStdWString(p.native()).toStdString();
}

inline std::filesystem::path utf8ToPath(const std::string& s) {
    return std::filesystem::path(QString::fromStdString(s).toStdWString());
}

std::string findCarPreview(const std::filesystem::path& carFolder) {
    // NTFS on Windows is case-insensitive; avoid redundant syscalls for uppercase extensions
#ifdef _WIN32
    static const std::vector<std::string> exts = { ".png", ".jpg", ".jpeg" };
#else
    static const std::vector<std::string> exts = { ".png", ".jpg", ".jpeg", ".PNG", ".JPG", ".JPEG" };
#endif

    std::error_code ec;

    // 1. Direct ui preview (e.g. ui/preview.png)
    std::filesystem::path uiDir = carFolder / "ui";
    if (std::filesystem::exists(uiDir, ec)) {
        for (const auto& ext : exts) {
            std::filesystem::path p = uiDir / ("preview" + ext);
            if (std::filesystem::exists(p, ec) && !ec) {
                return pathToUtf8(p);
            }
        }
    }

    // 2. Look in skins subdirectories (e.g. skins/<skin_name>/preview.png)
    std::filesystem::path skinsDir = carFolder / "skins";
    if (std::filesystem::exists(skinsDir, ec) && std::filesystem::is_directory(skinsDir, ec)) {
        for (const auto& skinEntry : std::filesystem::directory_iterator(skinsDir, ec)) {
            if (ec) break;
            if (skinEntry.is_directory(ec)) {
                for (const auto& ext : exts) {
                    std::filesystem::path p = skinEntry.path() / ("preview" + ext);
                    if (std::filesystem::exists(p, ec) && !ec) {
                        return pathToUtf8(p);
                    }
                }
            }
        }
    }

    // 3. Root car directory preview (e.g. preview.png)
    for (const auto& ext : exts) {
        std::filesystem::path p = carFolder / ("preview" + ext);
        if (std::filesystem::exists(p, ec) && !ec) {
            return pathToUtf8(p);
        }
    }

    // 4. Fallback to badge image if present
    std::filesystem::path badge = uiDir / "badge.png";
    if (std::filesystem::exists(badge, ec) && !ec) {
        return pathToUtf8(badge);
    }

    return "";
}

std::string findCarBadge(const std::filesystem::path& carFolder) {
#ifdef _WIN32
    static const std::vector<std::string> exts = { ".png", ".jpg", ".jpeg" };
#else
    static const std::vector<std::string> exts = { ".png", ".PNG", ".jpg", ".jpeg", ".JPG", ".JPEG" };
#endif
    std::error_code ec;

    std::filesystem::path uiDir = carFolder / "ui";
    if (std::filesystem::exists(uiDir, ec)) {
        for (const auto& ext : exts) {
            std::filesystem::path p = uiDir / ("badge" + ext);
            if (std::filesystem::exists(p, ec) && !ec) {
                return pathToUtf8(p);
            }
        }
        for (const auto& ext : exts) {
            std::filesystem::path p = uiDir / ("logo" + ext);
            if (std::filesystem::exists(p, ec) && !ec) {
                return pathToUtf8(p);
            }
        }
    }

    for (const auto& ext : exts) {
        std::filesystem::path p = carFolder / ("badge" + ext);
        if (std::filesystem::exists(p, ec) && !ec) {
            return pathToUtf8(p);
        }
    }

    return "";
}

} // namespace

ScannerEngine::ScannerEngine(std::shared_ptr<BrandDetector> detector, QObject* parent)
    : QObject(parent), m_detector(std::move(detector)) {
    connect(&m_watcher, &QFutureWatcher<std::vector<CarItem>>::finished, this, [this]() {
        m_isScanning = false;
        if (!m_cancelRequested) {
            emit scanFinished(m_watcher.result());
        }
    });
}

ScannerEngine::~ScannerEngine() {
    cancelScan();
    if (m_watcher.isRunning()) {
        m_watcher.waitForFinished();
    }
}

bool ScannerEngine::isScanning() const {
    return m_isScanning;
}

void ScannerEngine::cancelScan() {
    if (m_isScanning) {
        m_cancelRequested = true;
        m_watcher.cancel();
    }
}

void ScannerEngine::startScan(const QString& directoryPath) {
    if (m_isScanning) {
        cancelScan();
        m_watcher.waitForFinished();
    }

    m_isScanning = true;
    m_cancelRequested = false;

    QFuture<std::vector<CarItem>> future = QtConcurrent::run([this, directoryPath]() {
        return doScan(directoryPath);
    });

    m_watcher.setFuture(future);
}

bool ScannerEngine::parseCarJson(const std::filesystem::path& jsonPath, CarItem& car) {
    std::ifstream file(jsonPath, std::ios::binary | std::ios::ate);
    if (!file.is_open()) {
        car.isValidJson = false;
        car.parseError = "Could not open file";
        return false;
    }

    const std::streamsize fileSize = file.tellg();
    std::string content;
    if (fileSize > 0) {
        content.resize(static_cast<size_t>(fileSize));
        file.seekg(0, std::ios::beg);
        if (!file.read(content.data(), fileSize)) {
            content.clear();
        }
    }
    file.close();

    // Strip BOM if present
    if (content.size() >= 3 &&
        static_cast<unsigned char>(content[0]) == 0xEF &&
        static_cast<unsigned char>(content[1]) == 0xBB &&
        static_cast<unsigned char>(content[2]) == 0xBF) {
        content.erase(0, 3);
    }

    std::string sanitized = JsonWriter::sanitizeJsonContent(content);
    json j = json::parse(sanitized, nullptr, false, true);
    if (j.is_discarded()) {
        // Resilient regex extraction fallback for malformed mod JSONs
        static const std::regex nameRegex(R"RAW("name"\s*:\s*"((?:[^"\\]|\\.)*)")RAW");
        static const std::regex brandRegex(R"RAW("brand"\s*:\s*"((?:[^"\\]|\\.)*)")RAW");
        static const std::regex countryRegex(R"RAW("country"\s*:\s*"((?:[^"\\]|\\.)*)")RAW");
        static const std::regex authorRegex(R"RAW("author"\s*:\s*"((?:[^"\\]|\\.)*)")RAW");
        static const std::regex yearRegex(R"RAW("year"\s*:\s*"?([0-9]{4})"?)RAW");
        std::smatch m;

        if (std::regex_search(content, m, nameRegex)) car.name = m[1].str();
        else car.name = car.folderName;
        if (std::regex_search(content, m, brandRegex)) car.brand = m[1].str();
        if (std::regex_search(content, m, countryRegex)) car.country = m[1].str();
        if (std::regex_search(content, m, authorRegex)) car.author = m[1].str();
        if (std::regex_search(content, m, yearRegex)) {
            try { car.year = std::stoi(m[1].str()); } catch (...) { car.year = 0; }
        }

        car.isValidJson = true;
        return true;
    }

    // Safely extract string / number fields
    if (j.contains("name") && j["name"].is_string()) {
        car.name = j["name"].get<std::string>();
    } else {
        car.name = car.folderName;
    }

    if (j.contains("brand") && j["brand"].is_string()) {
        car.brand = j["brand"].get<std::string>();
    }

    if (j.contains("country") && j["country"].is_string()) {
        car.country = j["country"].get<std::string>();
    }

    if (j.contains("author") && j["author"].is_string()) {
        car.author = j["author"].get<std::string>();
    }

    if (j.contains("year")) {
        if (j["year"].is_number_integer()) {
            car.year = j["year"].get<int>();
        } else if (j["year"].is_string()) {
            try {
                car.year = std::stoi(j["year"].get<std::string>());
            } catch (...) {
                car.year = 0;
            }
        }
    }

    if (j.contains("tags") && j["tags"].is_array()) {
        for (const auto& tag : j["tags"]) {
            if (tag.is_string()) {
                car.tags.push_back(tag.get<std::string>());
            }
        }
    }

    return true;
}

std::vector<CarItem> ScannerEngine::doScan(const QString& directoryPath) {
    std::vector<CarItem> results;
    std::error_code ec;
    std::filesystem::path carsDir(directoryPath.toStdWString());

    if (!std::filesystem::exists(carsDir, ec) || !std::filesystem::is_directory(carsDir, ec)) {
        const QString err = "Specified directory does not exist or is not a directory: " + directoryPath;
        LOG_ERROR(err.toStdString());
        emit scanFailed(err);
        return results;
    }

    // Pass 1: Count candidate car subdirectories safely
    std::vector<std::filesystem::path> subdirs;
    try {
        for (const auto& entry : std::filesystem::directory_iterator(carsDir, ec)) {
            if (m_cancelRequested || ec) break;
            if (entry.is_directory(ec)) {
                subdirs.push_back(entry.path());
            }
        }
    } catch (const std::exception& ex) {
        const QString err = QString("Filesystem error reading directory: ") + ex.what();
        LOG_ERROR(err.toStdString());
        emit scanFailed(err);
        return results;
    }

    const int total = static_cast<int>(subdirs.size());
    emit scanStarted(total);
    LOG_INFO("Discovered " + std::to_string(total) + " candidate car folders in " + directoryPath.toStdString());

    // Pass 2: Inspect folders in parallel (read-only on BrandDetector)
    const size_t count = subdirs.size();
    results.resize(count);
    std::vector<bool> validItem(count, false);

    std::atomic<size_t> nextIndex{0};
    std::atomic<int> completed{0};
    const unsigned int hwThreads = std::thread::hardware_concurrency();
    const size_t workerCount = std::min<size_t>(std::max<unsigned int>(hwThreads, 2), std::max<size_t>(1, count));

    auto worker = [&]() {
        std::error_code localEc;
        while (!m_cancelRequested) {
            const size_t idx = nextIndex.fetch_add(1, std::memory_order_relaxed);
            if (idx >= count) break;

            const auto& carFolder = subdirs[idx];
            try {
                CarItem car;
                car.folderName = pathToUtf8(carFolder.filename());
                car.folderPath = pathToUtf8(carFolder);

                std::filesystem::path uiDir = carFolder / "ui";
                std::filesystem::path jsonPath = uiDir / "ui_car.json";

                if (std::filesystem::exists(jsonPath, localEc) && !localEc) {
                    car.jsonPath = pathToUtf8(jsonPath);
                    parseCarJson(jsonPath, car);
                } else {
                    car.name = car.folderName;
                    car.isValidJson = false;
                    car.parseError = "Missing ui/ui_car.json";
                }

                car.previewPath = findCarPreview(carFolder);
                car.badgePath = findCarBadge(carFolder);
                car.editedBrand = car.brand;
                car.editedCountry = car.country;

                if (!car.isBrandMissing() && car.isCountryMissing() && m_detector) {
                    auto countryOpt = m_detector->getCountryForBrand(car.brand);
                    if (countryOpt.has_value()) {
                        car.country = *countryOpt;
                        car.editedCountry = *countryOpt;
                    }
                }

                if (m_detector) {
                    DetectionResult det = m_detector->detect(car);
                    if (det.matched) {
                        car.suggestedBrand = det.brand;
                        car.suggestedCountry = det.country;
                        car.detectionConfidence = det.confidence;
                        car.detectionReason = det.reason;
                        car.hasSuggestion = true;
                        car.editedBrand = det.brand;
                        car.editedCountry = det.country;
                        car.isPendingSave = true;
                    } else if (car.isBrandMissing()) {
                        car.editedBrand = "Brand Not Found";
                        if (car.isCountryMissing()) {
                            car.editedCountry = "Unknown";
                        }
                        car.isPendingSave = false;
                    }
                } else if (car.isBrandMissing()) {
                    car.editedBrand = "Brand Not Found";
                    if (car.isCountryMissing()) {
                        car.editedCountry = "Unknown";
                    }
                    car.isPendingSave = false;
                }

                results[idx] = std::move(car);
                validItem[idx] = true;
            } catch (const std::exception& ex) {
                LOG_WARN("Error inspecting car folder: " + std::string(ex.what()));
            } catch (...) {
                LOG_WARN("Unknown error inspecting car folder.");
            }

            const int done = completed.fetch_add(1, std::memory_order_relaxed) + 1;
            if (done % 50 == 0 || done == total) {
                QString displayName = validItem[idx] ? QString::fromStdString(results[idx].name) : QString();
                emit scanProgress(done, total, displayName);
            }
        }
    };

    if (workerCount <= 1 || count < 16) {
        worker();
    } else {
        std::vector<std::thread> threads;
        threads.reserve(workerCount);
        for (size_t t = 0; t < workerCount; ++t) {
            threads.emplace_back(worker);
        }
        for (auto& th : threads) {
            th.join();
        }
    }

    // Compact valid items in original order
    std::vector<CarItem> compactResults;
    compactResults.reserve(count);
    for (size_t i = 0; i < count; ++i) {
        if (validItem[i]) {
            compactResults.push_back(std::move(results[i]));
        }
    }
    results = std::move(compactResults);

    // Register discovered brands single-threaded after parallel scan
    if (m_detector) {
        for (const auto& car : results) {
            if (!car.isBrandMissing()) {
                m_detector->registerDiscoveredBrand(car.brand, car.country, car.badgePath);
            }
        }
    }

    // Dynamic Badge Resolution: If a car mod did not bundle badge.png, inherit learned badge for its brand
    if (m_detector) {
        for (auto& car : results) {
            if (car.badgePath.empty() && !car.isBrandMissing()) {
                car.badgePath = m_detector->getBadgeForBrand(car.brand);
            }
            if (car.badgePath.empty() && !car.editedBrand.empty() && car.editedBrand != "Brand Not Found") {
                car.badgePath = m_detector->getBadgeForBrand(car.editedBrand);
            }
            if (car.badgePath.empty() && !car.suggestedBrand.empty()) {
                car.badgePath = m_detector->getBadgeForBrand(car.suggestedBrand);
            }
        }
    }

    LOG_SUCCESS("Scan completed. Loaded and inspected " + std::to_string(results.size()) + " cars.");
    return results;
}

} // namespace acbo
