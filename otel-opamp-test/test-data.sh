#!/bin/bash

echo "🧪 Generating Test Data for OpenTelemetry OpAMP Environment"
echo "=================================================="

# Function to send test metrics
send_metrics() {
    local endpoint=$1
    local duration=${2:-30s}
    local service_name=${3:-"test-service"}
    
    echo "📊 Sending metrics to $endpoint for $duration..."
    
    # Create a simple metrics payload
    cat << EOF | curl -i -X POST \
        -H "Content-Type: application/json" \
        -d @- \
        http://localhost:$endpoint/v1/metrics \
    2>/dev/null
{
  "resourceMetrics": [
    {
      "resource": {
        "attributes": [
          {
            "key": "service.name",
            "value": "$service_name"
          },
          {
            "key": "service.instance.id",
            "value": "test-instance-$(date +%s)"
          }
        ]
      },
      "scopeMetrics": [
        {
          "scope": {
            "name": "test.scope"
          },
          "metrics": [
            {
              "name": "test.counter",
              "description": "A test counter",
              "unit": "1",
              "data": {
                "dataPoints": [
                  {
                    "asInt": "100",
                    "timeUnixNano": "$(date +%s)000000000"
                  }
                ]
              }
            }
          ]
        }
      ]
    }
  ]
}
EOF
    
    echo "✅ Metrics sent to $endpoint"
}

# Function to send test traces
send_traces() {
    local endpoint=$1
    local duration=${2:-30s}
    local service_name=${3:-"test-service"}
    
    echo "🔍 Sending traces to $endpoint for $duration..."
    
    # Create a simple trace payload
    cat << EOF | curl -i -X POST \
        -H "Content-Type: application/json" \
        -d @- \
        http://localhost:$endpoint/v1/traces \
    2>/dev/null
{
  "resourceSpans": [
    {
      "resource": {
        "attributes": [
          {
            "key": "service.name",
            "value": "$service_name"
          },
          {
            "key": "service.instance.id", 
            "value": "test-instance-$(date +%s)"
          }
        ]
      },
      "scopeSpans": [
        {
          "scope": {
            "name": "test.scope"
          },
          "spans": [
            {
              "name": "test-operation",
              "kind": 1,
              "status": 1,
              "startTimeUnixNano": "$(date +%s)000000000",
              "endTimeUnixNano": "$(($(date +%s) + 10)000000000)",
              "attributes": [
                {
                  "key": "operation.type",
                  "value": "test"
                }
              ]
            }
          ]
        }
      ]
    }
  ]
}
EOF
    
    echo "✅ Traces sent to $endpoint"
}

# Function to send test logs
send_logs() {
    local endpoint=$1
    local duration=${2:-30s}
    local service_name=${3:-"test-service"}
    
    echo "📝 Sending logs to $endpoint for $duration..."
    
    # Create a simple log payload
    cat << EOF | curl -i -X POST \
        -H "Content-Type: application/json" \
        -d @- \
        http://localhost:$endpoint/v1/logs \
    2>/dev/null
{
  "resourceLogs": [
    {
      "resource": {
        "attributes": [
          {
            "key": "service.name",
            "value": "$service_name"
          },
          {
            "key": "service.instance.id",
            "value": "test-instance-$(date +%s)"
          }
        ]
      },
      "scopeLogs": [
        {
          "scope": {
            "name": "test.scope"
          },
          "logRecords": [
            {
              "timeUnixNano": "$(date +%s)000000000",
              "severityNumber": 9,
              "severityText": "INFO",
              "body": {
                "stringValue": "Test log message from $service_name at $(date)"
              },
              "attributes": [
                {
                  "key": "log.type",
                  "value": "test"
                }
              ]
            }
          ]
        }
      ]
    }
  ]
}
EOF
    
    echo "✅ Logs sent to $endpoint"
}

echo ""
echo "🎯 Test Scenarios:"
echo ""

# Send data to Gateway
echo "1. Sending to Gateway (localhost:4317):"
send_metrics 4317 30s "gateway-service"
send_traces 4317 30s "gateway-service"
send_logs 4317 30s "gateway-service"

echo ""
echo "2. Sending to Edge Collector 1 (localhost:14317):"
send_metrics 14317 30s "edge-service-1"
send_traces 14317 30s "edge-service-1"
send_logs 14317 30s "edge-service-1"

echo ""
echo "3. Sending to Edge Collector 2 (localhost:24317):"
send_metrics 24317 30s "edge-service-2"
send_traces 24317 30s "edge-service-2"
send_logs 24317 30s "edge-service-2"

echo ""
echo "4. Sending to Edge Collector 3 (localhost:34317):"
send_metrics 34317 30s "edge-service-3"
send_traces 34317 30s "edge-service-3"
send_logs 34317 30s "edge-service-3"

echo ""
echo "⏳ Waiting for data processing..."
sleep 10

echo ""
echo "🔗 Monitoring URLs:"
echo "  Grafana: http://localhost:3000 (admin/admin)"
echo "  Prometheus: http://localhost:9090"
echo "  Tempo: http://localhost:3200"
echo ""
echo "✅ Test data generation complete!"
echo "📊 Check Grafana dashboards for visualizations:"
echo "  - OpenTelemetry Overview: http://localhost:3000/d/opentelemetry-overview"
echo "  - Logs Monitoring: http://localhost:3000/d/logs-monitoring" 
echo "  - Traces Monitoring: http://localhost:3000/d/traces-monitoring"
