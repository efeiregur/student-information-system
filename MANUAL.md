# User Manual

The Student Information System is a command-line tool for managing student
records. Every command runs through the `./sis` wrapper, which executes it
inside the application container.

Before using any command, start the system once:

```bash
./scripts/start.sh
```

## Commands

### add

Adds a new student. All fields are required.

```bash
./sis add --id 1001 --name Ali --surname Yilmaz --dept CSE --email ali@school.edu
```

- `--id` must be a positive whole number and must be unique.
- `--email` must be a valid address and must be unique.
- On success: `Added student 1001.`

### list

Shows all students, ordered by id.

```bash
./sis list
```

If there are no students it prints `No students found.`

### update

Changes one or more fields of an existing student. Give `--id` plus at least
one field to change. The fields you leave out keep their current value.

```bash
./sis update --id 1001 --email ali.yilmaz@school.edu
./sis update --id 1001 --dept EEE --name Ali
```

- If the id does not exist: `No student with id 1001.`
- If no field is given: it tells you to pass at least one.

### delete

Removes a student by id.

```bash
./sis delete --id 1001
```

- On success: `Deleted student 1001.`
- If the id does not exist: `No student with id 1001.`

## Validation and errors

Input is checked before the database is touched. Invalid input is rejected with
a clear message, for example:

- `--id must be a positive number.`
- `email must look like name@example.com and be at most 100 characters.`

Duplicate id or email is caught by the database and reported as:

- `A student with this id or email already exists.`

## Logs

Every command and every error is written to `logs/sis.log` with a timestamp:

```
2026-12-15 12:01:45 [INFO] command: add --id 1001 ...
2026-12-15 12:01:46 [ERROR] add --id 1001 ... -> A student with this id or email already exists.
```

## Managing the system

| Command | What it does |
|---------|--------------|
| `./scripts/start.sh` | Start everything (safe to run again) |
| `./scripts/status.sh` | Show the state of containers, network, volume and database |
| `./scripts/stop.sh` | Stop and remove containers and network, keep the data |
| `./scripts/reset.sh` | Remove everything including the data |
| `./scripts/push.sh` | Push the application image to Docker Hub |
