# Student Information System (SIS) with Docker Containers

A C++ command-line Student Information System that stores student records in PostgreSQL.
It runs in two Docker containers (PostgreSQL + C++ app) on a private Docker network,
managed with Bash scripts. No Docker Compose.

> Status: **Complete** - full CRUD, validation, logging, tests and CI.

## Features
- [x] Add, list, update and delete students (ID, name, surname, department, email)
- [x] PostgreSQL connection with libpqxx, with transactions (commit/rollback)
- [x] Input validation, error handling and logging
- [x] Unit tests and a GitHub Actions CI pipeline
- [x] Two containers on a private Docker network, started with Bash scripts
- [x] PostgreSQL data kept in a named volume
- [x] Application image published on Docker Hub

## Architecture
| Container | Image | Role |
|-----------|-------|------|
| `sis-postgres` | `postgres:latest` (official) | Database, data in named volume `sis-pgdata` |
| `sis-app` | `efeiregur0/sis-project-app` | C++ CLI application |

Both containers are on the private bridge network `sis-network`.

## Project structure
```
.
├── src/            C++ source files
├── include/        C++ header files
├── tests/          Unit and integration tests
├── sql/            Database schema
├── scripts/        start.sh, stop.sh, reset.sh, status.sh, push.sh
├── .github/workflows/  CI pipeline
├── Dockerfile
├── CMakeLists.txt
└── .env.example
```

## Scripts
| Script | What it does |
|--------|--------------|
| `scripts/start.sh` | Creates the network and volume, starts PostgreSQL, waits with `pg_isready`, applies the schema, builds the image and runs the app container |
| `scripts/stop.sh` | Stops and removes the containers and the network, keeps the volume |
| `scripts/status.sh` | Shows the state of the containers, network, volume, database and image |
| `scripts/reset.sh` | Removes everything including the volume, so the data is deleted |
| `scripts/push.sh` | Pushes the application image to Docker Hub |
| `./sis` | Runs one CLI command in a new app container |

The scripts are idempotent, so they are safe to run more than once.

## Quick start
```bash
cp .env.example .env      # then edit the values
./scripts/start.sh
./sis add --id 1001 --name Ali --surname Yilmaz --dept CSE --email ali@school.edu
./sis list
./sis update --id 1001 --email ali.yilmaz@school.edu
./sis delete --id 1001
./scripts/stop.sh
```

See MANUAL.md for every command and INSTALL.md for a full setup guide.

## Docker Hub
The application image is public:

- Repository: https://hub.docker.com/r/efeiregur0/sis-project-app
- Tags: `latest`, `v1.0`

```bash
docker pull efeiregur0/sis-project-app:v1.0
```

## Tests
- **Unit tests** (17 checks, no database needed): validation and logger
- **Integration tests** (10 checks, real database): add, list, update, delete and the error cases

```bash
# unit tests
cmake -S . -B build && cmake --build build
./build/sis_tests

# integration tests (the system must be running)
./scripts/start.sh
./tests/integration_test.sh
```

CI runs the unit tests on every push and pull request.

## Documentation
- [INSTALL.md](INSTALL.md) - full setup from scratch
- [MANUAL.md](MANUAL.md) - every CLI command with examples
- [Wiki](https://github.com/efeiregur/student-information-system/wiki) - weekly progress notes

## License
MIT - see [LICENSE](LICENSE).
