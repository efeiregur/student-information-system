# Student Information System (SIS) with Docker Containers

A C++ command-line Student Information System that stores student records in PostgreSQL.
It runs in two Docker containers (PostgreSQL + C++ app) on a private Docker network,
managed with Bash scripts. No Docker Compose.

> Status: **Week 2 complete** - Docker orchestration and Bash scripts are working.
> Week 3 adds the C++ application (libpqxx, CRUD), tests and CI.

## Features
- [x] Two containers on a private Docker network, started with Bash scripts
- [x] PostgreSQL data kept in a named volume
- [x] Application image published on Docker Hub
- [ ] Add, list, update and delete students (ID, name, surname, department, email)
- [ ] PostgreSQL connection with libpqxx, with transactions (commit/rollback)
- [ ] Input validation, error handling and logging
- [ ] Unit and integration tests, GitHub Actions CI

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
├── scripts/        start.sh, stop.sh, reset.sh, status.sh, push.sh
├── .github/workflows/  CI pipeline
├── Dockerfile
├── CMakeLists.txt
└── .env.example
```

## Scripts
| Script | What it does |
|--------|--------------|
| `scripts/start.sh` | Creates the network and volume, starts PostgreSQL, waits with `pg_isready`, builds the image and runs the app container |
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
./scripts/status.sh
./sis add --id 1001 --name Ali --surname Yilmaz --dept CSE --email ali@school.edu
./sis list
./scripts/stop.sh
```

## Docker Hub
The application image is public:

- Repository: https://hub.docker.com/r/efeiregur0/sis-project-app
- Tags: `latest`, `v0.1`

```bash
docker pull efeiregur0/sis-project-app:latest
```

## Documentation
- [Wiki](https://github.com/efeiregur/student-information-system/wiki) - weekly progress notes
- INSTALL.md - installation (coming)
- MANUAL.md - user manual (coming)

## License
MIT - see [LICENSE](LICENSE).
