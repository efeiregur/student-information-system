#include "database.hpp"

#include <cstdlib>
#include <sstream>
#include <stdexcept>

namespace {

// Reads an environment variable, or returns the fallback when it is not set.
std::string env(const char* key, const std::string& fallback = "") {
    const char* value = std::getenv(key);
    return value ? std::string(value) : fallback;
}

}  // namespace

std::string Database::connectionString() {
    const std::string host = env("DB_HOST", "sis-postgres");
    const std::string port = env("POSTGRES_PORT", "5432");
    const std::string user = env("POSTGRES_USER");
    const std::string password = env("POSTGRES_PASSWORD");
    const std::string dbname = env("POSTGRES_DB");

    if (user.empty() || password.empty() || dbname.empty()) {
        throw std::runtime_error(
            "Database settings are missing. POSTGRES_USER, POSTGRES_PASSWORD and "
            "POSTGRES_DB must be set in .env");
    }

    std::ostringstream out;
    out << "host=" << host
        << " port=" << port
        << " user=" << user
        << " password=" << password
        << " dbname=" << dbname;
    return out.str();
}

Database::Database() : conn_(connectionString()) {}

std::vector<Student> Database::listStudents() {
    pqxx::work tx{conn_};
    const pqxx::result rows = tx.exec(
        "SELECT id, name, surname, department, email FROM students ORDER BY id");
    tx.commit();

    std::vector<Student> students;
    students.reserve(rows.size());
    for (const pqxx::row& row : rows) {
        Student student;
        student.id = row["id"].as<int>();
        student.name = row["name"].as<std::string>();
        student.surname = row["surname"].as<std::string>();
        student.department = row["department"].as<std::string>();
        student.email = row["email"].as<std::string>();
        students.push_back(student);
    }
    return students;
}

void Database::addStudent(const Student& student) {
    try {
        pqxx::work tx{conn_};
        tx.exec_params(
            "INSERT INTO students (id, name, surname, department, email) "
            "VALUES ($1, $2, $3, $4, $5)",
            student.id, student.name, student.surname, student.department,
            student.email);
        tx.commit();
    } catch (const pqxx::unique_violation&) {
        throw std::runtime_error(
            "A student with this id or email already exists.");
    }
}

bool Database::updateStudent(int id,
                             const std::optional<std::string>& name,
                             const std::optional<std::string>& surname,
                             const std::optional<std::string>& department,
                             const std::optional<std::string>& email) {
    try {
        pqxx::work tx{conn_};
        const pqxx::result result = tx.exec_params(
            "UPDATE students SET "
            "name = COALESCE($2::varchar, name), "
            "surname = COALESCE($3::varchar, surname), "
            "department = COALESCE($4::varchar, department), "
            "email = COALESCE($5::varchar, email) "
            "WHERE id = $1",
            id, name, surname, department, email);
        tx.commit();
        return result.affected_rows() > 0;
    } catch (const pqxx::unique_violation&) {
        throw std::runtime_error("Another student already uses this email.");
    }
}

bool Database::deleteStudent(int id) {
    pqxx::work tx{conn_};
    const pqxx::result result =
        tx.exec_params("DELETE FROM students WHERE id = $1", id);
    tx.commit();
    return result.affected_rows() > 0;
}
