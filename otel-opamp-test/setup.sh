#!/bin/bash

set -e

echo "Creating directory structure..."
mkdir -p otel-opamp-test/{opamp-server,gateway,edge-collector-{1,2,3},prometheus,tempo,grafana}

echo "Generating edge collector configs..."

# Generate edge-collector-2/config.yaml
sed 's/edge-collector-001/edge-collector-002/g; s/otel-edge-1/otel-edge-2/g; s/edge-host-1/edge-host-2/g; s/edge-collector-1/edge-collector-2/g' \
  edge-collector-1/config.yaml > edge-collector-2/config.yaml

# Generate edge-collector-3/config.yaml
sed 's/edge-collector-001/edge-collector-003/g; s/otel-edge-1/otel-edge-3/g; s/edge-host-1/edge-host-3/g; s/edge-collector-1/edge-collector-3/g' \
  edge-collector-1/config.yaml > edge-collector-3/config.yaml

echo "Building OpAMP server..."
cd opamp-server
docker build -t opamp-server:local .
cd ..

echo "Starting all services..."
docker-compose up -d

echo ""
echo "Waiting for services to be ready..."
sleep 15

echo ""
echo "========================================"
echo "Setup complete!"
echo "========================================"
echo ""
echo "Access URLs:"
echo "  - Grafana:        http://localhost:3000 (admin/admin)"
echo "  - Prometheus:     http://localhost:9090"
echo "  - Tempo:          http://localhost:3200"
echo "  - Loki:           http://localhost:3100"
echo "  - OpAMP Server:   ws://localhost:4320/v1/opamp"
echo ""
echo "Gateway:"
echo "  - OTLP gRPC:      localhost:4317"
echo "  - OTLP HTTP:      localhost:4318"
echo "  - Prometheus:     localhost:8889"
echo ""
echo "Edge Collectors:"
echo "  - Edge 1 OTLP:    localhost:14317 (gRPC), localhost:14318 (HTTP)"
echo "  - Edge 2 OTLP:    localhost:24317 (gRPC), localhost:24318 (HTTP)"
echo "  - Edge 3 OTLP:    localhost:34317 (gRPC), localhost:34318 (HTTP)"
echo ""
echo "To view logs:"
echo "  docker-compose logs -f [service-name]"
echo ""
echo "To stop:"
echo "  docker-compose down"
echo ""
