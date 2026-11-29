# Dockerfile for the C++ Student Information System
# Week 1: skeleton. libpqxx and the real build are added later.

# ---- Build stage ----
FROM ubuntu:24.04 AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
        g++ cmake make \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY CMakeLists.txt .
COPY src/ src/
COPY include/ include/
RUN cmake -S . -B build && cmake --build build

# ---- Runtime stage ----
FROM ubuntu:24.04
WORKDIR /app
COPY --from=build /app/build/sis /usr/local/bin/sis
ENTRYPOINT ["sis"]
