FROM golang:1.24-alpine AS builder

WORKDIR /app

# Clone OpAMP repository
RUN apk add --no-cache git
RUN git clone https://github.com/open-telemetry/opamp-go.git
WORKDIR /app/opamp-go/internal/examples/server

# Build server
RUN go build -o /opamp-server .

FROM alpine:latest
RUN apk --no-cache add ca-certificates
WORKDIR /root/
COPY --from=builder /opamp-server .

EXPOSE 4320

CMD ["./opamp-server"]
