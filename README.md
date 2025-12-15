# Sample Go Backend – Server Run Guide

This document describes how to **install Go** and run the **Go backend** on an Ubuntu server using **direct binary execution (`nohup`)**.

---

## Prerequisites

- Ubuntu server
- Git installed

Verify Git:
```bash
git --version
```

---

## Install Go (Official Method)

### 1. Download Go

```bash
cd /tmp
curl -LO https://go.dev/dl/go1.22.5.linux-amd64.tar.gz
```

---

### 2. Remove Existing Go (If Any)

```bash
sudo rm -rf /usr/local/go
```

---

### 3. Install Go

```bash
sudo tar -C /usr/local -xzf go1.22.5.linux-amd64.tar.gz
```

---

### 4. Configure PATH

```bash
echo 'export PATH=$PATH:/usr/local/go/bin' >> ~/.bashrc
source ~/.bashrc
```

---

### 5. Verify Installation

```bash
go version
```

Expected:
```
go version go1.22.5 linux/amd64
```

---

## Run Backend Using `nohup`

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

If a process is listed:
```bash
sudo kill -9 <PID>
```

Verify backend is stopped:
```bash
curl http://localhost:8080/health
```

Expected:
```
Connection refused
```

---

### 3. Prepare Backend

```bash
go mod tidy
go build -o go-sample-backend-app ./cmd/server
```

---

### 4. Start Backend Using `nohup`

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

Verify port:
```bash
lsof -i :8080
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

## Quick Restart Flow

```bash
pkill go-sample-backend-app || true
nohup ./go-sample-backend-app >> backend.log 2>&1 &
```

---

## Notes

- Binary name defines the process name
- `nohup` is suitable for testing and simple environments
- For production, prefer **systemd** for auto-restart and logging
- Health endpoint: `/health`
- Default backend port: `8080`

---

End of document.
