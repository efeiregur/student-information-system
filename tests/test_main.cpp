// Unit tests for the validation and logger modules.
// These do not need a database, so they run fast in CI.
#include "logger.hpp"
#include "validation.hpp"

#include <cstdlib>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>

namespace {

int failures = 0;
int checks = 0;

void expect(bool condition, const std::string& name) {
    ++checks;
    if (condition) {
        std::cout << "  ok   " << name << '\n';
    } else {
        ++failures;
        std::cout << "  FAIL " << name << '\n';
    }
}

// Runs a function and reports whether it threw, which is what we expect
// from an invalid input.
template <typename Fn>
bool throws(Fn fn) {
    try {
        fn();
        return false;
    } catch (const std::exception&) {
        return true;
    }
}

void emailTests() {
    expect(validation::isValidEmail("ali@school.edu"), "valid email");
    expect(validation::isValidEmail("a.b_c@sub.domain.org"), "valid email with dots");
    expect(!validation::isValidEmail("abc"), "no at sign rejected");
    expect(!validation::isValidEmail("a@b"), "no domain dot rejected");
    expect(!validation::isValidEmail("a b@c.co"), "space rejected");
    expect(!validation::isValidEmail(""), "empty rejected");
}

void checkTests() {
    expect(throws([] { validation::checkId(0); }), "id zero rejected");
    expect(throws([] { validation::checkId(-1); }), "id negative rejected");
    expect(!throws([] { validation::checkId(1); }), "id positive accepted");
    expect(throws([] { validation::checkEmail("nope"); }), "checkEmail throws on bad");
    expect(throws([] { validation::checkName("name", std::string(51, 'x')); }),
           "name over 50 rejected");
    expect(!throws([] { validation::checkName("name", "Ali"); }), "short name accepted");
    expect(throws([] { validation::checkName("name", "   "); }), "blank name rejected");
    expect(throws([] { validation::checkDepartment(""); }), "empty department rejected");
}

void loggerTests() {
    const std::string path = "/tmp/sis_unit_test.log";
    std::remove(path.c_str());
    setenv("SIS_LOG_FILE", path.c_str(), 1);

    logger::info("unit test info");
    logger::error("unit test error");

    std::ifstream file(path);
    std::string content((std::istreambuf_iterator<char>(file)),
                        std::istreambuf_iterator<char>());

    expect(content.find("[INFO]") != std::string::npos, "info line written");
    expect(content.find("[ERROR]") != std::string::npos, "error line written");
    expect(content.find("unit test info") != std::string::npos, "info message written");
}

}  // namespace

int main() {
    std::cout << "Email validation:\n";
    emailTests();
    std::cout << "Field checks:\n";
    checkTests();
    std::cout << "Logger:\n";
    loggerTests();

    std::cout << '\n' << (checks - failures) << "/" << checks << " checks passed.\n";
    return failures == 0 ? 0 : 1;
}
