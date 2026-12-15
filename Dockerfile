# Dockerfile for the C++ Student Information System.
# Multi-stage: the build stage compiles with libpqxx, the runtime stage
# only keeps the binary and the shared library it needs.

# ---- Build stage ----
FROM ubuntu:24.04 AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
        g++ cmake make pkg-config libpqxx-dev \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY CMakeLists.txt .
COPY src/ src/
COPY include/ include/
RUN cmake -S . -B build && cmake --build build

# ---- Runtime stage ----
FROM ubuntu:24.04
RUN apt-get update && apt-get install -y --no-install-recommends \
        libpqxx-7.8t64 \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=build /app/build/sis /usr/local/bin/sis
ENTRYPOINT ["sis"]
