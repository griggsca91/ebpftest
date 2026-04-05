# Stage 1: Build the Go application and generate bpftrace script
FROM golang:1.25-alpine AS builder

WORKDIR /app

RUN apk add --no-cache binutils bash

COPY go.mod main.go ./

COPY scripts/generate-bt.sh /usr/local/bin/

RUN chmod +x /usr/local/bin/generate-bt.sh && \
    bash /usr/local/bin/generate-bt.sh

# Stage 2: Runtime image with bpftrace
FROM debian:trixie-slim

RUN apt-get update && \
    apt-get install -y bpftrace && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY --from=builder /app/server .
COPY --from=builder /app/latency.bt .

EXPOSE 8083

CMD ["./server"]
