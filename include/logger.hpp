#ifndef SIS_LOGGER_HPP
#define SIS_LOGGER_HPP

#include <string>

// Appends timestamped lines to a log file.
// The path comes from the SIS_LOG_FILE environment variable,
// falling back to /app/logs/sis.log inside the container.
namespace logger {

void info(const std::string& message);
void error(const std::string& message);

}  // namespace logger

#endif
