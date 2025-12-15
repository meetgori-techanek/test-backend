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
