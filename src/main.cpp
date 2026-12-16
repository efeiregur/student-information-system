// Student Information System - entry point
#include "database.hpp"
#include "logger.hpp"
#include "validation.hpp"

#include <iomanip>
#include <iostream>
#include <map>
#include <optional>
#include <stdexcept>
#include <string>
#include <vector>

// Collects --key value pairs that follow the command name.
static std::map<std::string, std::string> parseOptions(int argc, char* argv[]) {
    std::map<std::string, std::string> options;
    for (int i = 2; i < argc; ++i) {
        const std::string flag = argv[i];
        if (flag.rfind("--", 0) != 0) {
            throw std::runtime_error("Unexpected argument: " + flag);
        }
        if (i + 1 >= argc) {
            throw std::runtime_error("Missing value for " + flag);
        }
        options[flag.substr(2)] = argv[++i];
    }
    return options;
}

static std::string require(const std::map<std::string, std::string>& options,
                           const std::string& key) {
    const auto found = options.find(key);
    if (found == options.end() || found->second.empty()) {
        throw std::runtime_error("Missing required option: --" + key);
    }
    return found->second;
}

// Returns the value when the flag was given, nothing when it was not.
static std::optional<std::string> optional(
    const std::map<std::string, std::string>& options, const std::string& key) {
    const auto found = options.find(key);
    if (found == options.end()) {
        return std::nullopt;
    }
    if (found->second.empty()) {
        throw std::runtime_error("--" + key + " cannot be empty");
    }
    return found->second;
}

static int parseId(const std::string& raw) {
    std::size_t used = 0;
    int id = 0;
    try {
        id = std::stoi(raw, &used);
    } catch (const std::exception&) {
        used = 0;
    }
    // stoi stops at the first non-digit, so "1001abc" would become 1001.
    // Reject the value unless the whole string was a number.
    if (used == 0 || used != raw.size()) {
        throw std::runtime_error("--id must be a number, got: " + raw);
    }
    return id;
}

static void printUsage() {
    std::cout << "Usage: sis <command> [options]\n"
              << "Commands:\n"
              << "  add     --id <id> --name <name> --surname <surname> --dept <dept> --email <email>\n"
              << "  list\n"
              << "  update  --id <id> [--name ..] [--surname ..] [--dept ..] [--email ..]\n"
              << "  delete  --id <id>\n";
}

static int listCommand() {
    Database db;
    const std::vector<Student> students = db.listStudents();

    if (students.empty()) {
        std::cout << "No students found.\n";
        return 0;
    }

    std::cout << std::left
              << std::setw(8) << "ID"
              << std::setw(16) << "Name"
              << std::setw(16) << "Surname"
              << std::setw(12) << "Dept"
              << "Email\n";

    for (const Student& student : students) {
        std::cout << std::left
                  << std::setw(8) << student.id
                  << std::setw(16) << student.name
                  << std::setw(16) << student.surname
                  << std::setw(12) << student.department
                  << student.email << '\n';
    }

    std::cout << '\n' << students.size() << " student(s).\n";
    return 0;
}

static int addCommand(const std::map<std::string, std::string>& options) {
    Student student;
    student.id = parseId(require(options, "id"));
    student.name = require(options, "name");
    student.surname = require(options, "surname");
    student.department = require(options, "dept");
    student.email = require(options, "email");

    validation::checkId(student.id);
    validation::checkName("name", student.name);
    validation::checkName("surname", student.surname);
    validation::checkDepartment(student.department);
    validation::checkEmail(student.email);

    Database db;
    db.addStudent(student);
    std::cout << "Added student " << student.id << ".\n";
    return 0;
}

static int updateCommand(const std::map<std::string, std::string>& options) {
    const int id = parseId(require(options, "id"));
    const auto name = optional(options, "name");
    const auto surname = optional(options, "surname");
    const auto department = optional(options, "dept");
    const auto email = optional(options, "email");

    if (!name && !surname && !department && !email) {
        throw std::runtime_error(
            "Nothing to update. Give at least one of --name, --surname, "
            "--dept, --email.");
    }

    validation::checkId(id);
    if (name) validation::checkName("name", *name);
    if (surname) validation::checkName("surname", *surname);
    if (department) validation::checkDepartment(*department);
    if (email) validation::checkEmail(*email);

    Database db;
    if (!db.updateStudent(id, name, surname, department, email)) {
        std::cerr << "No student with id " << id << ".\n";
        return 1;
    }
    std::cout << "Updated student " << id << ".\n";
    return 0;
}

static int deleteCommand(const std::map<std::string, std::string>& options) {
    const int id = parseId(require(options, "id"));
    validation::checkId(id);

    Database db;
    if (!db.deleteStudent(id)) {
        std::cerr << "No student with id " << id << ".\n";
        return 1;
    }
    std::cout << "Deleted student " << id << ".\n";
    return 0;
}

int main(int argc, char* argv[]) {
    if (argc < 2) {
        printUsage();
        return 1;
    }

    const std::string command = argv[1];

    std::string argline = command;
    for (int i = 2; i < argc; ++i) {
        argline += ' ';
        argline += argv[i];
    }

    try {
        logger::info("command: " + argline);
        if (command == "list") {
            return listCommand();
        }
        if (command == "add") {
            return addCommand(parseOptions(argc, argv));
        }
        if (command == "update") {
            return updateCommand(parseOptions(argc, argv));
        }
        if (command == "delete") {
            return deleteCommand(parseOptions(argc, argv));
        }
        std::cerr << "Unknown command: " << command << "\n\n";
        printUsage();
        return 1;
    } catch (const std::exception& error) {
        logger::error(argline + " -> " + error.what());
        std::cerr << "Error: " << error.what() << '\n';
        return 1;
    }
}
