# Sample Go Backend – Server Run Guide

This document describes how to run the **Go backend** on an Ubuntu server using **manual execution**, **Docker**, and **Docker Compose**, and how to **push/pull images from Docker Hub**.

---

## Prerequisites

- Go (>= 1.22) installed  
- Git installed  
- Docker installed  

Verify:
```bash
go version
git --version
docker --version
```

---

## Run Manually (Binary + nohup)

### 1. Clone Repository

```bash
git clone https://github.com/meetgori-techanek/test-backend.git
cd test-backend
```

---

### 2. Stop Existing Backend (If Any)

```bash
sudo lsof -i :8080
```

If a PID is found:
```bash
sudo kill -9 <PID>
```

---

### 3. Build Backend Binary

```bash
go mod tidy
go build -o go-sample-backend-app ./cmd/server
```

---

### 4. Run Backend Using `nohup`

```bash
nohup ./go-sample-backend-app >> backend.log 2>&1 &
```

---

### 5. Verify Backend

```bash
curl http://localhost:8080/health
```

Expected:
```json
{"status":"up"}
```

---

### 6. View Logs

```bash
tail -f backend.log
```

---

### 7. Stop Backend

```bash
pkill go-sample-backend-app
```

---

## Run Using Docker

### 1. Clone Repository

```bash
git clone https://github.com/meetgori-techanek/test-backend.git
cd test-backend
```

---

### 2. Dockerfile

Create `Dockerfile`:

```dockerfile
# -------- Build stage --------
FROM golang:1.22-alpine AS builder

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build -o go-sample-backend-app ./cmd/server

# -------- Runtime stage --------
FROM gcr.io/distroless/base-debian12

WORKDIR /app
COPY --from=builder /app/go-sample-backend-app .

EXPOSE 8080

USER nonroot:nonroot
CMD ["/app/go-sample-backend-app"]
```

---

### 3. Build Docker Image

```bash
docker build -t meetgori1/go-sample-backend-app:latest .
```

---

### 4. Stop Existing Container (If Any)

```bash
docker rm -f go-sample-backend-app || true
```

---

### 5. Run Backend Container

```bash
docker run -d \
  --name go-sample-backend-app \
  -p 8080:8080 \
  meetgori1/go-sample-backend-app:latest
```

---

### 6. Verify Backend

```bash
curl http://localhost:8080/health
```

---

### 7. View Logs

```bash
docker logs go-sample-backend-app
```

---

### 8. Stop & Remove Container

```bash
docker stop go-sample-backend-app
docker rm go-sample-backend-app
```

---

## Docker Login & Push Backend Image

### 1. Login to Docker Hub

```bash
docker login -u meetgori1
```

---

### 2. (Optional) Tag Image with Version

```bash
docker tag meetgori1/go-sample-backend-app:latest \
  meetgori1/go-sample-backend-app:v1.0.0
```

---

### 3. Push Image to Docker Hub

```bash
docker push meetgori1/go-sample-backend-app:latest
docker push meetgori1/go-sample-backend-app:v1.0.0
```

---

### 4. Pull Image on Another Server

```bash
docker pull meetgori1/go-sample-backend-app:latest
```

---

## Run Using Docker Compose

### 1. Create `docker-compose.yml`

```yaml
version: "3.9"

services:
  backend:
    image: meetgori1/go-sample-backend-app:latest
    container_name: go-sample-backend-app
    ports:
      - "8080:8080"
```

---

### 2. Start Backend

```bash
docker compose up -d
```

---

### 3. Verify Status

```bash
docker compose ps
curl http://localhost:8080/health
```

---

### 4. View Logs

```bash
docker compose logs -f backend
```

---

### 5. Stop & Remove Containers

```bash
docker compose down
```

---

## Notes

- Backend exposes health endpoint: `/health`
- Default port: `8080`
- No runtime configuration required
- Same image works for:
  - Docker
  - Docker Compose
  - Kubernetes
- Distroless image is secure and production-ready

---

End of document.
