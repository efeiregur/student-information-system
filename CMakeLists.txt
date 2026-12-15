cmake_minimum_required(VERSION 3.16)
project(sis LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(PkgConfig REQUIRED)
pkg_check_modules(PQXX REQUIRED IMPORTED_TARGET libpqxx)

include_directories(include)

add_executable(sis src/main.cpp src/database.cpp src/validation.cpp src/logger.cpp)
target_link_libraries(sis PRIVATE PkgConfig::PQXX)

# Unit tests (validation + logger, no database needed).
# Only built when the tests are present, so the Docker image,
# which does not copy tests/, still builds.
if(EXISTS "${CMAKE_SOURCE_DIR}/tests/test_main.cpp")
    enable_testing()
    add_executable(sis_tests tests/test_main.cpp src/validation.cpp src/logger.cpp)
    add_test(NAME unit_tests COMMAND sis_tests)
endif()
