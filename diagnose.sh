#!/bin/bash

# ═══════════════════════════════════════════════════════════════
# OBSERVABILITY LAB - DIAGNOSTIC TOOL
# ═══════════════════════════════════════════════════════════════

set -e

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_header() {
    echo -e "\n${BLUE}╔════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║ $1${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════╝${NC}\n"
}

print_ok() {
    echo -e "${GREEN}✓${NC} $1"
}

print_fail() {
    echo -e "${RED}✗${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_info() {
    echo -e "${YELLOW}ℹ${NC} $1"
}

# ─────────────────────────────────────────────────────
# DOCKER CHECKS
# ─────────────────────────────────────────────────────

check_docker() {
    print_header "Docker & Docker Compose"
    
    # Check Docker
    if command -v docker &> /dev/null; then
        DOCKER_VERSION=$(docker --version)
        print_ok "$DOCKER_VERSION"
    else
        print_fail "Docker not found"
        return 1
    fi
    
    # Check Docker Compose
    if command -v docker-compose &> /dev/null; then
        COMPOSE_VERSION=$(docker-compose --version)
        print_ok "$COMPOSE_VERSION"
    else
        print_fail "Docker Compose not found"
        return 1
    fi
    
    # Check Docker daemon
    if docker ps > /dev/null 2>&1; then
        print_ok "Docker daemon is running"
    else
        print_fail "Docker daemon is not running"
        return 1
    fi
}

# ─────────────────────────────────────────────────────
# CONTAINER STATUS
# ─────────────────────────────────────────────────────

check_containers() {
    print_header "Container Status"
    
    # Check if docker-compose.yml exists
    if [ ! -f "docker-compose.yml" ]; then
        print_warn "docker-compose.yml not found in current directory"
        return 1
    fi
    
    echo "Container Status:"
    docker-compose ps
    
    echo ""
    echo "Container Health:"
    
    containers=("prometheus" "grafana" "jaeger" "elasticsearch" "kibana" "nodejs-app" "python-app" "redis" "postgres")
    
    for container in "${containers[@]}"; do
        status=$(docker inspect "$container" 2>/dev/null | jq -r '.[0].State.Status // "missing"' 2>/dev/null || echo "missing")
        
        case "$status" in
            "running")
                print_ok "$container: Running"
                ;;
            "exited")
                print_fail "$container: Exited"
                ;;
            "missing")
                print_warn "$container: Not found"
                ;;
            *)
                print_warn "$container: $status"
                ;;
        esac
    done
}

# ─────────────────────────────────────────────────────
# CONNECTIVITY CHECKS
# ─────────────────────────────────────────────────────

check_connectivity() {
    print_header "Service Connectivity"
    
    services=(
        "prometheus:9090:/:-/api/v1/targets"
        "grafana:3000:/api/health"
        "jaeger:16686:/?simple"
        "kibana:5601:/api/status"
        "elasticsearch:9200:/"
        "nodejs-app:3001:/health"
        "python-app:8000:/health"
    )
    
    for service in "${services[@]}"; do
        IFS=':' read -r name port path <<< "$service"
        
        if curl -sf "http://localhost:$port$path" > /dev/null 2>&1; then
            print_ok "$name (port $port)"
        else
            print_fail "$name (port $port) - unreachable"
        fi
    done
}

# ─────────────────────────────────────────────────────
# METRICS CHECKS
# ─────────────────────────────────────────────────────

check_metrics() {
    print_header "Prometheus Metrics Collection"
    
    echo "Scrape Targets Status:"
    
    # Get targets from Prometheus
    targets=$(curl -s http://localhost:9090/api/v1/targets 2>/dev/null || echo "")
    
    if [ -z "$targets" ]; then
        print_fail "Could not reach Prometheus"
        return 1
    fi
    
    # Count UP targets
    up_count=$(echo "$targets" | jq '[.data.activeTargets[] | select(.health == "up")] | length' 2>/dev/null || echo "0")
    down_count=$(echo "$targets" | jq '[.data.activeTargets[] | select(.health == "down")] | length' 2>/dev/null || echo "0")
    
    print_ok "$up_count targets UP"
    
    if [ "$down_count" -gt 0 ]; then
        print_fail "$down_count targets DOWN"
        
        # List down targets
        echo ""
        echo "Down targets:"
        echo "$targets" | jq '.data.activeTargets[] | select(.health == "down") | "\(.labels.job): \(.lastError)"' 2>/dev/null
    fi
}

# ─────────────────────────────────────────────────────
# RESOURCE USAGE
# ─────────────────────────────────────────────────────

check_resources() {
    print_header "Resource Usage"
    
    echo "Docker memory usage:"
    docker stats --no-stream --format "table {{.Container}}\t{{.MemUsage}}" 2>/dev/null | head -10
    
    echo ""
    echo "Disk space:"
    df -h | grep -E '^/dev|Filesystem'
    
    echo ""
    echo "Docker volume usage:"
    docker volume ls --format "{{.Name}}\t{{.Driver}}" 2>/dev/null | head -10
}

# ─────────────────────────────────────────────────────
# LOG ANALYSIS
# ─────────────────────────────────────────────────────

check_logs() {
    print_header "Recent Errors in Logs"
    
    services=("prometheus" "grafana" "jaeger" "elasticsearch" "nodejs-app" "python-app")
    
    for service in "${services[@]}"; do
        echo ""
        echo "=== $service ==="
        errors=$(docker-compose logs "$service" 2>/dev/null | grep -i "error\|failed\|fatal" | tail -3 || echo "No errors found")
        
        if [ -z "$errors" ] || [ "$errors" = "No errors found" ]; then
            print_ok "$service: No errors"
        else
            echo "$errors"
        fi
    done
}

# ─────────────────────────────────────────────────────
# PROMETHEUS QUERIES
# ─────────────────────────────────────────────────────

check_prometheus_data() {
    print_header "Prometheus Data Availability"
    
    queries=(
        "http_requests_total"
        "http_request_duration_seconds_bucket"
        "process_resident_memory_bytes"
        "db_query_duration_seconds"
        "cache_hits_total"
    )
    
    for query in "${queries[@]}"; do
        result=$(curl -s "http://localhost:9090/api/v1/query?query=$query" 2>/dev/null | jq '.data.result | length' 2>/dev/null || echo "0")
        
        if [ "$result" -gt "0" ]; then
            print_ok "$query: $result time series"
        else
            print_warn "$query: No data available"
        fi
    done
}

# ─────────────────────────────────────────────────────
# ELASTICSEARCH CHECKS
# ─────────────────────────────────────────────────────

check_elasticsearch() {
    print_header "Elasticsearch Status"
    
    # Check health
    health=$(curl -s http://localhost:9200/_cluster/health 2>/dev/null || echo "")
    
    if [ -z "$health" ]; then
        print_fail "Elasticsearch unreachable"
        return 1
    fi
    
    status=$(echo "$health" | jq -r '.status' 2>/dev/null || echo "unknown")
    nodes=$(echo "$health" | jq -r '.number_of_nodes' 2>/dev/null || echo "0")
    
    print_ok "Cluster status: $status"
    print_ok "Active nodes: $nodes"
    
    # Check indices
    echo ""
    echo "Indices:"
    curl -s http://localhost:9200/_cat/indices?v 2>/dev/null | head -10
}

# ─────────────────────────────────────────────────────
# DATABASE CHECKS
# ─────────────────────────────────────────────────────

check_databases() {
    print_header "Database Connectivity"
    
    # PostgreSQL
    echo "PostgreSQL:"
    if docker exec postgres pg_isready -U postgres > /dev/null 2>&1; then
        print_ok "PostgreSQL is responding"
    else
        print_fail "PostgreSQL not responding"
    fi
    
    # Redis
    echo ""
    echo "Redis:"
    if docker exec redis redis-cli ping > /dev/null 2>&1; then
        print_ok "Redis is responding"
    else
        print_fail "Redis not responding"
    fi
}

# ─────────────────────────────────────────────────────
# JAEGER CHECKS
# ─────────────────────────────────────────────────────

check_jaeger() {
    print_header "Jaeger Tracing"
    
    # Check if Jaeger has traces
    traces=$(curl -s "http://localhost:16686/api/traces?service=nodejs-app" 2>/dev/null | jq '.data | length' 2>/dev/null || echo "0")
    
    if [ "$traces" -gt "0" ]; then
        print_ok "Found $traces traces for nodejs-app"
    else
        print_warn "No traces found - run load test first"
    fi
    
    traces_python=$(curl -s "http://localhost:16686/api/traces?service=python-app" 2>/dev/null | jq '.data | length' 2>/dev/null || echo "0")
    
    if [ "$traces_python" -gt "0" ]; then
        print_ok "Found $traces_python traces for python-app"
    else
        print_warn "No traces found for python-app"
    fi
}

# ─────────────────────────────────────────────────────
# FULL DIAGNOSTIC
# ─────────────────────────────────────────────────────

run_full_diagnostic() {
    print_info "Running full diagnostic..."
    
    errors=0
    
    # Run checks
    check_docker || ((errors++))
    check_containers || ((errors++))
    check_connectivity || ((errors++))
    check_metrics || ((errors++))
    check_resources
    check_logs
    check_prometheus_data
    check_elasticsearch || true
    check_databases || true
    check_jaeger || true
    
    # Summary
    print_header "Diagnostic Summary"
    
    if [ "$errors" -eq "0" ]; then
        print_ok "All critical services are operational"
        echo ""
        echo "Next steps:"
        echo "  1. Open Grafana: http://localhost:3000"
        echo "  2. Open Prometheus: http://localhost:9090"
        echo "  3. Open Jaeger: http://localhost:16686"
        echo "  4. Run tests: bash test-scripts.sh health"
    else
        print_fail "$errors critical issues found"
        echo ""
        echo "Troubleshooting steps:"
        echo "  1. Check logs: docker-compose logs <service>"
        echo "  2. Restart services: docker-compose restart"
        echo "  3. Check disk space: df -h"
        echo "  4. Verify memory: docker stats"
    fi
}

# ─────────────────────────────────────────────────────
# MAIN
# ─────────────────────────────────────────────────────

main() {
    if [ "$1" = "--quick" ]; then
        check_docker
        check_containers
        check_connectivity
    else
        run_full_diagnostic
    fi
}

main "$@"
