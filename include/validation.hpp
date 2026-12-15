#ifndef SIS_VALIDATION_HPP
#define SIS_VALIDATION_HPP

#include <string>

// Input checks shared by the add and update commands.
// Each throws std::runtime_error with a clear message when the value is invalid.
namespace validation {

void checkId(int id);
void checkName(const std::string& field, const std::string& value);
void checkDepartment(const std::string& value);
void checkEmail(const std::string& value);

bool isValidEmail(const std::string& value);

}  // namespace validation

#endif
