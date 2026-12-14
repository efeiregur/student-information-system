// Student Information System - entry point
#include "database.hpp"

#include <iomanip>
#include <iostream>
#include <string>
#include <vector>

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

int main(int argc, char* argv[]) {
    if (argc < 2) {
        printUsage();
        return 1;
    }

    const std::string command = argv[1];

    try {
        if (command == "list") {
            return listCommand();
        }
        std::cerr << "Command '" << command << "' is not implemented yet.\n";
        return 1;
    } catch (const std::exception& error) {
        std::cerr << "Error: " << error.what() << '\n';
        return 1;
    }
}
