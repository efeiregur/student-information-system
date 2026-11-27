# Student Information System (SIS) with Docker Containers

A C++ command-line Student Information System that stores student records in PostgreSQL.
It runs in two Docker containers (PostgreSQL + C++ app) on a private Docker network,
managed with Bash scripts. No Docker Compose.

> Status: **Week 1 – project setup and skeleton**

## Features (planned)
- Add, list, update and delete students (ID, name, surname, department, email)
- PostgreSQL connection with libpqxx, with transactions (commit/rollback)
- Input validation, error handling and logging
- Unit and integration tests, GitHub Actions CI

## Architecture
| Container | Image | Role |
|-----------|-------|------|
| `sis-postgres` | `postgres:latest` (official) | Database, data in named volume `sis-pgdata` |
| `sis-app` | `<school-username>/sis-project-app` | C++ CLI application |

Both containers are on the private bridge network `sis-network`.

## Project structure
```
.
├── src/            C++ source files
├── include/        C++ header files
├── tests/          Unit and integration tests
├── scripts/        start.sh, stop.sh, reset.sh, status.sh, push.sh
├── .github/workflows/  CI pipeline
├── Dockerfile
├── CMakeLists.txt
└── .env.example
```

## Quick start
```bash
cp .env.example .env      # then edit the values
./scripts/start.sh
./sis add --id 1001 --name Ali --surname Yilmaz --dept CSE --email ali@school.edu
./sis list
./scripts/stop.sh
```

## Docker Hub
Image: `https://hub.docker.com/r/<school-username>/sis-project-app` (added in Week 2)

## Documentation
- INSTALL.md – installation (coming)
- MANUAL.md – user manual (coming)

## License
MIT – see [LICENSE](LICENSE).
