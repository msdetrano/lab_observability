#!/bin/bash

# ═══════════════════════════════════════════════════════════════
# OBSERVABILITY LAB - TEST SCRIPTS
# ═══════════════════════════════════════════════════════════════
# Scripts para testar diferentes aspectos da observabilidade

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuração
NODE_APP="http://localhost:3001"
PYTHON_APP="http://localhost:8000"
PROMETHEUS="http://localhost:9090"
GRAFANA="http://localhost:3000"
JAEGER="http://localhost:16686"
KIBANA="http://localhost:5601"

# ─────────────────────────────────────────────────────
# HELPER FUNCTIONS
# ─────────────────────────────────────────────────────

print_header() {
    echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}▶ $1${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

check_health() {
    local app=$1
    local name=$2
    
    if curl -sf "$app/health" > /dev/null 2>&1; then
        print_success "$name is healthy"
        return 0
    else
        print_error "$name is not responding"
        return 1
    fi
}

# ─────────────────────────────────────────────────────
# HEALTH CHECKS
# ─────────────────────────────────────────────────────

test_health() {
    print_header "Health Checks"
    
    check_health "$NODE_APP" "Node.js App" || return 1
    check_health "$PYTHON_APP" "Python App" || return 1
    
    # Verificar Prometheus
    if curl -sf "$PROMETHEUS/-/healthy" > /dev/null 2>&1; then
        print_success "Prometheus is healthy"
    else
        print_error "Prometheus is not responding"
        return 1
    fi
    
    print_info "Dashboards:"
    echo "  • Grafana: $GRAFANA (admin/admin)"
    echo "  • Prometheus: $PROMETHEUS"
    echo "  • Jaeger: $JAEGER"
    echo "  • Kibana: $KIBANA"
}

# ─────────────────────────────────────────────────────
# LOAD TESTING
# ─────────────────────────────────────────────────────

test_load_light() {
    print_header "Light Load Test (100 requests)"
    
    print_info "Testing Node.js app..."
    for i in {1..100}; do
        curl -s "$NODE_APP/api/users" > /dev/null
        [ $((i % 10)) -eq 0 ] && echo -n "."
    done
    echo ""
    
    print_info "Testing Python app..."
    for i in {1..100}; do
        curl -s "$PYTHON_APP/api/data" > /dev/null
        [ $((i % 10)) -eq 0 ] && echo -n "."
    done
    echo ""
    
    print_success "Load test completed"
}

test_load_medium() {
    print_header "Medium Load Test (1000 requests with concurrency)"
    
    print_info "Testing Node.js app with 10 concurrent requests..."
    for i in {1..100}; do
        for j in {1..10}; do
            curl -s "$NODE_APP/api/users" > /dev/null &
        done
        wait
        [ $((i % 10)) -eq 0 ] && echo -n "."
    done
    echo ""
    
    print_success "Medium load test completed"
}

test_load_heavy() {
    print_header "Heavy Load Test (Sustained for 60 seconds)"
    
    print_info "Run this command manually:"
    echo "  wrk -t4 -c50 -d60s $NODE_APP/api/users"
    echo ""
    echo "  Or with Apache Bench:"
    echo "  ab -n 5000 -c 20 $NODE_APP/api/users"
}

# ─────────────────────────────────────────────────────
# LATENCY TESTING
# ─────────────────────────────────────────────────────

test_latency() {
    print_header "Latency Testing"
    
    print_info "Testing Node.js /api/users (database query)..."
    for i in {1..5}; do
        start=$(date +%s%N)
        result=$(curl -s "$NODE_APP/api/users")
        end=$(date +%s%N)
        duration=$(( (end - start) / 1000000 ))
        echo "  Request $i: ${duration}ms"
    done
    
    print_info "Testing Python /api/data..."
    for i in {1..5}; do
        start=$(date +%s%N)
        result=$(curl -s "$PYTHON_APP/api/data")
        end=$(date +%s%N)
        duration=$(( (end - start) / 1000000 ))
        echo "  Request $i: ${duration}ms"
    done
    
    print_info "Testing slow endpoint (intentional delay)..."
    curl -s "$PYTHON_APP/api/slow?duration=2" > /dev/null
    print_success "Slow endpoint test completed"
}

# ─────────────────────────────────────────────────────
# ERROR TESTING
# ─────────────────────────────────────────────────────

test_errors() {
    print_header "Error Testing"
    
    print_info "Triggering intentional error in Node.js app..."
    curl -s "$NODE_APP/api/error" | jq . 2>/dev/null || curl -s "$NODE_APP/api/error"
    
    print_info "Triggering intentional error in Python app..."
    curl -s "$PYTHON_APP/api/error" | jq . 2>/dev/null || curl -s "$PYTHON_APP/api/error"
    
    print_success "Error tests completed - check logs in Kibana and traces in Jaeger"
}

# ─────────────────────────────────────────────────────
# CACHE TESTING
# ─────────────────────────────────────────────────────

test_cache() {
    print_header "Cache Hit/Miss Testing"
    
    print_info "Testing cache on Python search endpoint (100 requests)..."
    local hits=0
    
    for i in {1..100}; do
        response=$(curl -s "$PYTHON_APP/api/search?query=test$i")
        cache_hit=$(echo "$response" | jq -r '.cache_hit' 2>/dev/null || echo "unknown")
        
        if [ "$cache_hit" = "true" ]; then
            ((hits++))
        fi
        
        [ $((i % 20)) -eq 0 ] && echo -n "."
    done
    echo ""
    
    echo "  Cache hits: $hits/100"
    echo "  Hit rate: $((hits))%"
    
    print_success "Cache test completed"
}

# ─────────────────────────────────────────────────────
# TRACING TESTING
# ─────────────────────────────────────────────────────

test_tracing() {
    print_header "Distributed Tracing Testing"
    
    print_info "Making request to generate trace..."
    trace_response=$(curl -s "$NODE_APP/api/users")
    trace_id=$(echo "$trace_response" | jq -r '.trace_id' 2>/dev/null || echo "unknown")
    
    echo "  Trace ID: $trace_id"
    echo ""
    print_info "View in Jaeger UI:"
    echo "  1. Open: $JAEGER"
    echo "  2. Service: nodejs-app"
    echo "  3. Look for trace starting with: GET /api/users"
    
    print_info "Cross-service tracing:"
    echo "  Generate requests that span both apps to see distributed traces"
}

# ─────────────────────────────────────────────────────
# MEMORY LEAK TESTING
# ─────────────────────────────────────────────────────

test_memory_leak() {
    print_header "Memory Leak Detection Test"
    
    print_info "Running sustained load for 5 minutes to check memory growth..."
    print_info "Monitor in Grafana: process_resident_memory_bytes"
    
    echo "  Starting requests..."
    start_time=$(date +%s)
    
    for i in {1..300}; do
        curl -s "$NODE_APP/api/users" > /dev/null &
        
        if [ $((i % 30)) -eq 0 ]; then
            elapsed=$(($(date +%s) - start_time))
            echo "  Progress: ${elapsed}s (request $i)"
        fi
        
        sleep 1
    done
    
    print_info "Memory test running - check Grafana dashboard"
    print_info "Look for memory_resident_memory_bytes metric"
    echo "  If memory keeps growing → likely memory leak"
    echo "  If memory stabilizes → normal behavior"
}

# ─────────────────────────────────────────────────────
# PROMETHEUS QUERY TESTING
# ─────────────────────────────────────────────────────

test_prometheus_queries() {
    print_header "Prometheus Query Testing"
    
    print_info "Fetching metrics..."
    
    # Taxa de requisição
    echo ""
    echo "HTTP Request Rate (last 1 minute):"
    curl -s "$PROMETHEUS/api/v1/query?query=rate(http_requests_total%5B1m%5D)" | jq '.data.result' 2>/dev/null || echo "  (Use Prometheus UI to run queries)"
    
    # Latência P95
    echo ""
    echo "Latency P95 (last 5 minutes):"
    curl -s "$PROMETHEUS/api/v1/query?query=histogram_quantile(0.95,http_request_duration_seconds)" | jq '.data.result' 2>/dev/null || echo "  (Use Prometheus UI to run queries)"
    
    print_info "Useful PromQL queries:"
    echo "  • Request rate: rate(http_requests_total[1m])"
    echo "  • Error rate: rate(http_requests_total{status_code=\"5xx\"}[1m])"
    echo "  • Latency P99: histogram_quantile(0.99, http_request_duration_seconds)"
    echo "  • Memory usage: process_resident_memory_bytes / 1073741824"
    echo "  • Cache hit rate: rate(cache_hits_total[5m]) / rate(http_requests_total[5m])"
}

# ─────────────────────────────────────────────────────
# LOG TESTING
# ─────────────────────────────────────────────────────

test_logs() {
    print_header "Logging Test"
    
    print_info "Generating log entries..."
    
    # Requisições normais
    for i in {1..10}; do
        curl -s "$PYTHON_APP/api/data" > /dev/null
    done
    
    # Requisições com erro
    curl -s "$NODE_APP/api/error" > /dev/null 2>&1
    curl -s "$PYTHON_APP/api/error" > /dev/null 2>&1
    
    print_success "Logs generated"
    
    print_info "View logs in Kibana:"
    echo "  1. Open: $KIBANA"
    echo "  2. Index: logs-*"
    echo "  3. Filter by:"
    echo "     • level: ERROR"
    echo "     • service: nodejs-app"
    echo "     • trace_id: <trace_id>"
}

# ─────────────────────────────────────────────────────
# COMPREHENSIVE TEST
# ─────────────────────────────────────────────────────

test_comprehensive() {
    print_header "Comprehensive Test Suite"
    
    test_health
    test_load_light
    test_latency
    test_errors
    test_cache
    test_tracing
    test_logs
    
    print_header "All Tests Completed!"
    
    echo -e "\n${GREEN}Next Steps:${NC}"
    echo "  1. Open Grafana: $GRAFANA"
    echo "  2. Create dashboard with:"
    echo "     • http_requests_total"
    echo "     • histogram_quantile(0.99, http_request_duration_seconds)"
    echo "     • rate(http_requests_total{status_code=\"5xx\"}[1m])"
    echo "  3. Check Jaeger: $JAEGER"
    echo "  4. View Logs: $KIBANA"
}

# ─────────────────────────────────────────────────────
# MAIN
# ─────────────────────────────────────────────────────

main() {
    if [ -z "$1" ]; then
        echo "Usage: $0 <test_name>"
        echo ""
        echo "Available tests:"
        echo "  health           - Check if all services are running"
        echo "  load-light       - Light load test (100 requests)"
        echo "  load-medium      - Medium load test (1000 requests)"
        echo "  load-heavy       - Heavy load test (manual)"
        echo "  latency          - Test latency/response times"
        echo "  errors           - Trigger intentional errors"
        echo "  cache            - Test cache hit/miss rates"
        echo "  tracing          - Generate distributed traces"
        echo "  memory-leak      - Test for memory leaks"
        echo "  prometheus       - Test Prometheus queries"
        echo "  logs             - Generate and view logs"
        echo "  comprehensive    - Run all tests"
        echo ""
        return 1
    fi
    
    case "$1" in
        health)
            test_health
            ;;
        load-light)
            test_load_light
            ;;
        load-medium)
            test_load_medium
            ;;
        load-heavy)
            test_load_heavy
            ;;
        latency)
            test_latency
            ;;
        errors)
            test_errors
            ;;
        cache)
            test_cache
            ;;
        tracing)
            test_tracing
            ;;
        memory-leak)
            test_memory_leak
            ;;
        prometheus)
            test_prometheus_queries
            ;;
        logs)
            test_logs
            ;;
        comprehensive)
            test_comprehensive
            ;;
        *)
            print_error "Unknown test: $1"
            return 1
            ;;
    esac
}

main "$@"
