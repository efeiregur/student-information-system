# Installation

How to get the Student Information System running from scratch on Ubuntu.

## Requirements

- Ubuntu (the project is developed and tested on Ubuntu 24.04)
- Docker Engine
- Git

Only Docker and Git are needed on the host. The C++ compiler, CMake and
libpqxx are installed inside the build container, not on your machine.

## Install Docker

```bash
sudo apt-get update
sudo apt-get install -y docker.io
sudo systemctl enable --now docker
```

Add your user to the docker group so you can run docker without sudo
(log out and back in afterwards):

```bash
sudo usermod -aG docker "$USER"
```

Check it works:

```bash
docker info
```

## Get the project

```bash
git clone https://github.com/efeiregur/student-information-system.git
cd student-information-system
```

## Configure

Copy the example environment file and edit the values (at least set a real
`POSTGRES_PASSWORD`):

```bash
cp .env.example .env
nano .env
```

The `.env` file holds the database user, password and name, plus the Docker
network, volume and image names. It is git-ignored, so your password is never
committed.

## Start

```bash
./scripts/start.sh
```

This creates the network and volume, starts PostgreSQL, applies the schema,
builds the application image and runs it once. When it finishes you can use the
CLI (see MANUAL.md):

```bash
./sis list
```

## Stop

```bash
./scripts/stop.sh     # stop, keep the data
./scripts/reset.sh    # stop and delete the data
```

## Run the tests

The unit tests build and run without a database. The host needs g++, CMake and
libpqxx for this (`sudo apt-get install g++ cmake pkg-config libpqxx-dev`):

```bash
cmake -S . -B build
cmake --build build
./build/sis_tests
```

The integration tests run the real CLI against the database, so start the
system first:

```bash
./scripts/start.sh
./tests/integration_test.sh
```
