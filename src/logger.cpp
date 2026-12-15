#include "logger.hpp"

#include <chrono>
#include <cstdlib>
#include <ctime>
#include <fstream>
#include <iomanip>
#include <sstream>

namespace {

std::string logPath() {
    const char* fromEnv = std::getenv("SIS_LOG_FILE");
    return fromEnv ? std::string(fromEnv) : "/app/logs/sis.log";
}

std::string timestamp() {
    const auto now = std::chrono::system_clock::now();
    const std::time_t t = std::chrono::system_clock::to_time_t(now);
    std::tm tm{};
    localtime_r(&t, &tm);
    std::ostringstream out;
    out << std::put_time(&tm, "%Y-%m-%d %H:%M:%S");
    return out.str();
}

// Writing to the log must never break the command itself,
// so a failed open is ignored silently.
void write(const std::string& level, const std::string& message) {
    std::ofstream file(logPath(), std::ios::app);
    if (!file) {
        return;
    }
    file << timestamp() << " [" << level << "] " << message << '\n';
}

}  // namespace

namespace logger {

void info(const std::string& message) { write("INFO", message); }
void error(const std::string& message) { write("ERROR", message); }

}  // namespace logger
