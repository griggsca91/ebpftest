# Docker + Taskfile Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create a multi-stage Dockerfile that builds the Go app and runs it in debian:trixie with bpftrace installed, exposing port 8083. Create a Taskfile for building and running the container.

**Architecture:** Multi-stage Docker build (golang:1.25 → debian:trixie-slim + bpftrace). Update main.go to use port 8083. Taskfile provides `build` and `run` tasks.

**Tech Stack:** Docker, Task (taskfile.dev), Go, bpftrace, debian:trixie

---

## File Structure

| File | Purpose |
|------|---------|
| `Dockerfile` | Multi-stage build definition |
| `Taskfile.yml` | Build and run automation |
| `main.go` | Update port from 8080 to 8083 |

---

## Task 1: Update main.go to use port 8083

**Files:**
- Modify: `main.go` (line with `addr := ":8080"`)

- [ ] **Step 1: Change port from 8080 to 8083**

Change:
```go
addr := ":8080"
```
To:
```go
addr := ":8083"
```

- [ ] **Step 2: Verify the change**

Run: `grep "addr :=" main.go`
Expected: `addr := ":8083"`

---

## Task 2: Create Multi-Stage Dockerfile

**Files:**
- Create: `Dockerfile`

- [ ] **Step 1: Write the Dockerfile**

```dockerfile
# Stage 1: Build the Go application
FROM golang:1.25-alpine AS builder

WORKDIR /app

# Copy go mod and source files
COPY go.mod main.go ./

# Build the binary
RUN go build -o server main.go

# Stage 2: Runtime image with bpftrace
FROM debian:trixie-slim

# Install bpftrace
RUN apt-get update && \
    apt-get install -y bpftrace && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy the binary from builder stage
COPY --from=builder /app/server .

# Expose port 8083
EXPOSE 8083

# Run the server
CMD ["./server"]
```

- [ ] **Step 2: Verify Dockerfile syntax**

Run: `docker build -t random-book-server:latest . 2>&1 | head -20`
Expected: Build completes successfully (may take a few minutes on first run)

---

## Task 3: Create Taskfile

**Files:**
- Create: `Taskfile.yml`

- [ ] **Step 1: Write the Taskfile**

```yaml
version: '3'

tasks:
  build:
    desc: Build the Docker image
    cmds:
      - docker build -t random-book-server:latest .

  run:
    desc: Run the Docker container on port 8083
    cmds:
      - docker run -d -p 8083:8083 --name random-book-server random-book-server:latest

  stop:
    desc: Stop and remove the container
    cmds:
      - docker stop random-book-server 2>/dev/null || true
      - docker rm random-book-server 2>/dev/null || true

  logs:
    desc: View container logs
    cmds:
      - docker logs -f random-book-server

  test:
    desc: Test the endpoint
    cmds:
      - curl -s http://localhost:8083/api/random-book
```

- [ ] **Step 2: Verify Taskfile is valid YAML**

Run: `task --version` (to check task is installed) or `cat Taskfile.yml | head -10`
Expected: No errors, valid YAML structure

---

## Task 4: Test the Complete Setup

**Files:**
- All files created above

- [ ] **Step 1: Build the Docker image**

Run: `task build`
Expected: Docker image builds successfully, ending with something like:
```
Successfully tagged random-book-server:latest
```

- [ ] **Step 2: Run the container**

Run: `task run`
Expected: Container starts, container ID printed

- [ ] **Step 3: Test the endpoint**

Run: `sleep 2 && curl -s http://localhost:8083/api/random-book`
Expected: JSON response like `{"title":"1984","author":"George Orwell","year":1949}`

- [ ] **Step 4: Verify bpftrace is installed in container**

Run: `docker exec random-book-server which bpftrace`
Expected: `/usr/bin/bpftrace`

- [ ] **Step 5: Clean up**

Run: `task stop`
Expected: Container stopped and removed

---

## Plan Self-Review

**Spec coverage check:**
- ✅ Multi-stage Dockerfile - Task 2
- ✅ golang:1.25 build stage - Task 2
- ✅ debian:trixie runtime stage - Task 2
- ✅ bpftrace installed - Task 2
- ✅ Port 8083 exposed - Task 2 + Task 1 (code change)
- ✅ Taskfile with build task - Task 3
- ✅ Taskfile with run task - Task 3

**Placeholder scan:**
- ✅ No TBD/TODO/fill in details
- ✅ Complete Dockerfile provided
- ✅ Complete Taskfile provided
- ✅ Exact commands with expected output

**Type consistency:**
- ✅ Port 8083 consistent across main.go, Dockerfile, and Taskfile
