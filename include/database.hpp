#ifndef SIS_DATABASE_HPP
#define SIS_DATABASE_HPP

#include <pqxx/pqxx>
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

private:
    static std::string connectionString();

    pqxx::connection conn_;
};

#endif
