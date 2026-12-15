#ifndef SIS_DATABASE_HPP
#define SIS_DATABASE_HPP

#include <pqxx/pqxx>
#include <optional>
#include <string>
#include <vector>

// One row of the students table.
struct Student {
    int id{};
    std::string name;
    std::string surname;
    std::string department;
    std::string email;
};

// Owns the PostgreSQL connection and runs the queries the CLI needs.
class Database {
public:
    Database();

    std::vector<Student> listStudents();
    void addStudent(const Student& student);
    bool updateStudent(int id,
                       const std::optional<std::string>& name,
                       const std::optional<std::string>& surname,
                       const std::optional<std::string>& department,
                       const std::optional<std::string>& email);
    bool deleteStudent(int id);

private:
    static std::string connectionString();

    pqxx::connection conn_;
};

#endif
