#include "validation.hpp"

#include <regex>
#include <stdexcept>

namespace validation {

namespace {
bool isBlank(const std::string& value) {
    return value.find_first_not_of(" \t") == std::string::npos;
}
}  // namespace

void checkId(int id) {
    if (id <= 0) {
        throw std::runtime_error("--id must be a positive number.");
    }
}

void checkName(const std::string& field, const std::string& value) {
    if (isBlank(value)) {
        throw std::runtime_error(field + " must not be empty.");
    }
    if (value.size() > 50) {
        throw std::runtime_error(field + " must be at most 50 characters.");
    }
}

void checkDepartment(const std::string& value) {
    if (isBlank(value)) {
        throw std::runtime_error("department must not be empty.");
    }
    if (value.size() > 50) {
        throw std::runtime_error("department must be at most 50 characters.");
    }
}

bool isValidEmail(const std::string& value) {
    static const std::regex pattern(
        R"(^[^@\s]+@[^@\s]+\.[^@\s]+$)");
    return value.size() <= 100 && std::regex_match(value, pattern);
}

void checkEmail(const std::string& value) {
    if (!isValidEmail(value)) {
        throw std::runtime_error(
            "email must look like name@example.com and be at most 100 "
            "characters.");
    }
}

}  // namespace validation
