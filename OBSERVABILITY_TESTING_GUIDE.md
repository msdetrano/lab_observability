# 🚀 Ambiente Completo de Teste com Observabilidade em Docker

Guia prático para setup, testes e monitoramento em uma stack moderna de SRE/DevOps.

---

## 📋 Índice

1. [Arquitetura do Ambiente](#arquitetura)
2. [Setup Rápido](#setup-rápido)
3. [Componentes e Ferramentas](#componentes)
4. [Aplicações de Exemplo](#aplicações)
5. [Testes por Ferramenta](#testes)
6. [O Que Observar](#observação)
7. [Troubleshooting](#troubleshooting)

---

## 🏗️ Arquitetura do Ambiente {#arquitetura}

```
┌─────────────────────────────────────────────────────────────────┐
│                         APLICAÇÕES                              │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐            │
│  │  Node.js App │ │ Python App   │ │  Go Service  │            │
│  │  (express)   │ │  (FastAPI)   │ │  (gin)       │            │
│  └──────────────┘ └──────────────┘ └──────────────┘            │
└─────────────────────────────────────────────────────────────────┘
           │                    │                   │
           │ Prometheus metrics │ OpenTelemetry    │
           │ JSON logs          │ Traces           │
           └────────────────────┼───────────────────┘
                                │
┌──────────────────────────────────────────────────────────────────┐
│                    OBSERVABILIDADE & LOGGING                    │
│  ┌────────────┐  ┌──────────┐  ┌────────────┐  ┌────────────┐  │
│  │ Prometheus │  │ Grafana  │  │ Loki/ELK   │  │  Jaeger    │  │
│  │ (metrics)  │  │(dashboards)│ │ (logs)     │  │ (traces)   │  │
│  └────────────┘  └──────────┘  └────────────┘  └────────────┘  │
└──────────────────────────────────────────────────────────────────┘
```

### Componentes:

| Ferramenta | Porta | Função | URL |
|-----------|-------|--------|-----|
| **Prometheus** | 9090 | Métricas | http://localhost:9090 |
| **Grafana** | 3000 | Dashboards | http://localhost:3000 |
| **Jaeger UI** | 6831/UDP, 6832/UDP | Distributed Tracing | http://localhost:16686 |
| **Loki** | 3100 | Log Aggregation | - (backend) |
| **Elasticsearch** | 9200 | Log Storage | http://localhost:9200 |
| **Kibana** | 5601 | Log Visualization | http://localhost:5601 |
| **Node.js App** | 3001 | Exemplo (express) | http://localhost:3001 |
| **Python App** | 8000 | Exemplo (FastAPI) | http://localhost:8000 |
| **Redis** | 6379 | Cache/Queue | - |
| **PostgreSQL** | 5432 | Database | - |

---

## ⚡ Setup Rápido {#setup-rápido}

### Pré-requisitos:
```bash
# Verificar instalação
docker --version      # >= 20.10
docker-compose --version  # >= 1.29
```

### 1️⃣ Clonar/Preparar estrutura:
```bash
mkdir -p observability-lab
cd observability-lab

# Criar diretórios para dados persistentes
mkdir -p {prometheus,grafana,elasticsearch,kibana,logs}
```

### 2️⃣ Copiar docker-compose.yml:
```bash
# Veja a seção "docker-compose.yml" abaixo
# Copie e salve como: docker-compose.yml
```

### 3️⃣ Iniciar stack:
```bash
docker-compose up -d

# Verificar status
docker-compose ps
docker-compose logs -f
```

### 4️⃣ Acessar dashboards:
- **Grafana**: http://localhost:3000 (admin/admin)
- **Prometheus**: http://localhost:9090
- **Jaeger**: http://localhost:16686
- **Kibana**: http://localhost:5601

---

## 🔧 Componentes {#componentes}

### Prometheus (Métricas)

**O que faz**: Coleta métricas time-series das aplicações em intervalos regulares.

**Configuração (`prometheus.yml`)**:
```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']

  - job_name: 'nodejs-app'
    static_configs:
      - targets: ['nodejs-app:3001']
    metrics_path: '/metrics'

  - job_name: 'python-app'
    static_configs:
      - targets: ['python-app:8000']
    metrics_path: '/metrics'
```

**Métricas importantes**:
- `http_requests_total`: Total de requisições
- `http_request_duration_seconds`: Latência
- `process_resident_memory_bytes`: Memória
- `nodejs_event_loop_lag_seconds`: Lag do event loop

---

### Grafana (Dashboards)

**O que faz**: Visualiza métricas do Prometheus em gráficos em tempo real.

**Data Sources** a configurar:
1. Prometheus (http://prometheus:9090)
2. Elasticsearch (http://elasticsearch:9200)
3. Loki (http://loki:3100)

**Dashboards prontos** a importar:
- Node Exporter Full (ID: 1860)
- Prometheus Stats (ID: 3662)
- Application Metrics (ID: 3291)

---

### Jaeger (Distributed Tracing)

**O que faz**: Rastreia requisições através de múltiplos serviços (trace distribuído).

**Portas**:
- **6831/UDP**: Jaeger agent (aplicações enviam spans)
- **6832/UDP**: Jaeger zipkin thrift compact
- **16686**: Jaeger UI

**Exemplo de trace**:
```
GET /api/users (Node.js) 
  → Query PostgreSQL (200ms)
  → Query Redis (50ms)
  → Call Python service (150ms)
    → ML inference (100ms)
    
Total: 500ms
```

---

### Elasticsearch + Kibana (Logging)

**O que faz**: Armazena e visualiza logs estruturados.

**Índices criados**:
- `logs-app-*`: Logs da aplicação
- `logs-docker-*`: Logs de containers
- `logs-system-*`: Logs do sistema

**Campos importantes**:
```json
{
  "timestamp": "2024-01-15T10:30:00Z",
  "level": "ERROR",
  "service": "nodejs-app",
  "message": "Database connection failed",
  "trace_id": "abc123def456",
  "span_id": "xyz789",
  "user_id": "user_123",
  "duration_ms": 1500
}
```

---

### Loki (Log Aggregation)

**O que faz**: Alternativa leve ao ELK, otimizada para logs com labels.

**Vantagens**:
- Menor footprint de memória
- Integra nativamente com Grafana
- Scraping via Promtail

---

## 💻 Aplicações de Exemplo {#aplicações}

### Node.js + Express (com Prometheus)

**Arquivo: `node-app.js`**

```javascript
const express = require('express');
const client = require('prom-client');
const jaeger = require('jaeger-client');

const app = express();
const port = 3001;

// ─────────────────────────────────────────────────────
// PROMETHEUS METRICS
// ─────────────────────────────────────────────────────
const register = new client.Registry();
client.collectDefaultMetrics({ register });

const httpRequestDuration = new client.Histogram({
  name: 'http_request_duration_seconds',
  help: 'Duration of HTTP requests in seconds',
  labelNames: ['method', 'route', 'status_code'],
  buckets: [0.1, 0.5, 1, 2, 5],
  registers: [register],
});

const httpRequestTotal = new client.Counter({
  name: 'http_requests_total',
  help: 'Total number of HTTP requests',
  labelNames: ['method', 'route', 'status_code'],
  registers: [register],
});

const databaseDuration = new client.Histogram({
  name: 'database_query_duration_seconds',
  help: 'Database query duration in seconds',
  labelNames: ['operation', 'table'],
  registers: [register],
});

const cacheHits = new client.Counter({
  name: 'cache_hits_total',
  help: 'Cache hits',
  labelNames: ['cache_name'],
  registers: [register],
});

// ─────────────────────────────────────────────────────
// JAEGER TRACING
// ─────────────────────────────────────────────────────
const initJaeger = () => {
  const config = {
    serviceName: 'nodejs-app',
    sampler: {
      type: 'const',
      param: 1,
    },
    reporter: {
      agentHost: 'jaeger',
      agentPort: 6831,
      logSpans: true,
    },
  };

  return jaeger.initTracer(config);
};

const tracer = initJaeger();

// ─────────────────────────────────────────────────────
// MIDDLEWARE
// ─────────────────────────────────────────────────────
app.use((req, res, next) => {
  const startTime = Date.now();
  const span = tracer.startSpan(`${req.method} ${req.path}`);

  res.on('finish', () => {
    const duration = (Date.now() - startTime) / 1000;
    
    httpRequestDuration.observe(
      {
        method: req.method,
        route: req.path,
        status_code: res.statusCode,
      },
      duration
    );

    httpRequestTotal.inc({
      method: req.method,
      route: req.path,
      status_code: res.statusCode,
    });

    span.finish();
  });

  next();
});

// ─────────────────────────────────────────────────────
// ROTAS
// ─────────────────────────────────────────────────────

// Health Check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', service: 'nodejs-app', timestamp: new Date() });
});

// Endpoint que simula query ao banco
app.get('/api/users', async (req, res) => {
  const span = tracer.startSpan('get_users');

  try {
    // Simular latência de BD
    const dbSpan = tracer.startSpan('db_query', { childOf: span });
    const startDb = Date.now();
    await new Promise(resolve => setTimeout(resolve, 100 + Math.random() * 200));
    const dbDuration = (Date.now() - startDb) / 1000;
    
    databaseDuration.observe(
      { operation: 'SELECT', table: 'users' },
      dbDuration
    );
    dbSpan.finish();

    res.json({
      users: [
        { id: 1, name: 'Alice', email: 'alice@example.com' },
        { id: 2, name: 'Bob', email: 'bob@example.com' },
        { id: 3, name: 'Charlie', email: 'charlie@example.com' },
      ],
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  } finally {
    span.finish();
  }
});

// Cache hit/miss simulation
app.get('/api/products', (req, res) => {
  const span = tracer.startSpan('get_products');

  // Simular cache
  if (Math.random() > 0.3) {
    cacheHits.inc({ cache_name: 'products' });
    res.set('X-Cache', 'HIT');
  } else {
    res.set('X-Cache', 'MISS');
  }

  res.json({
    products: [
      { id: 1, name: 'Product A', price: 99.99 },
      { id: 2, name: 'Product B', price: 149.99 },
    ],
  });

  span.finish();
});

// Simular erro
app.get('/api/error', (req, res) => {
  const span = tracer.startSpan('error_endpoint');
  
  const error = new Error('Intentional error for testing');
  span.log({ event: 'error', message: error.message });
  
  res.status(500).json({ error: error.message });
  span.finish();
});

// Métricas do Prometheus
app.get('/metrics', async (req, res) => {
  res.set('Content-Type', register.contentType);
  res.end(await register.metrics());
});

// ─────────────────────────────────────────────────────
// START SERVER
// ─────────────────────────────────────────────────────
app.listen(port, () => {
  console.log(`✅ Node.js app listening on port ${port}`);
  console.log(`📊 Metrics available at http://localhost:${port}/metrics`);
});
```

**Instalação de dependências**:
```bash
npm install express prom-client jaeger-client
```

---

### Python + FastAPI (com OpenTelemetry)

**Arquivo: `python-app.py`**

```python
from fastapi import FastAPI, HTTPException
from prometheus_client import Counter, Histogram, generate_latest, CollectorRegistry
import time
import random
import asyncio
import logging
from opentelemetry import trace, metrics
from opentelemetry.exporter.jaeger.thrift import JaegerExporter
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import BatchSpanProcessor
from opentelemetry.instrumentation.fastapi import FastAPIInstrumentor
from opentelemetry.instrumentation.sqlalchemy import SQLAlchemyInstrumentor
from opentelemetry.instrumentation.requests import RequestsInstrumentor

# ─────────────────────────────────────────────────────
# LOGGING
# ─────────────────────────────────────────────────────
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# ─────────────────────────────────────────────────────
# JAEGER TRACING
# ─────────────────────────────────────────────────────
jaeger_exporter = JaegerExporter(
    agent_host_name='jaeger',
    agent_port=6831,
)
trace.set_tracer_provider(TracerProvider())
trace.get_tracer_provider().add_span_processor(
    BatchSpanProcessor(jaeger_exporter)
)
tracer = trace.get_tracer(__name__)

# ─────────────────────────────────────────────────────
# PROMETHEUS METRICS
# ─────────────────────────────────────────────────────
registry = CollectorRegistry()

http_requests_total = Counter(
    'http_requests_total',
    'Total HTTP requests',
    ['method', 'endpoint', 'status'],
    registry=registry
)

http_request_duration = Histogram(
    'http_request_duration_seconds',
    'HTTP request duration in seconds',
    ['method', 'endpoint'],
    buckets=(0.05, 0.1, 0.25, 0.5, 1.0, 2.5, 5.0),
    registry=registry
)

ml_inference_duration = Histogram(
    'ml_inference_duration_seconds',
    'ML model inference duration',
    ['model_name'],
    registry=registry
)

database_queries = Counter(
    'database_queries_total',
    'Total database queries',
    ['operation', 'table'],
    registry=registry
)

# ─────────────────────────────────────────────────────
# FASTAPI APP
# ─────────────────────────────────────────────────────
app = FastAPI(title="Python Observability App")

# Instrumentar FastAPI
FastAPIInstrumentor.instrument_app(app)
RequestsInstrumentor().instrument()

# ─────────────────────────────────────────────────────
# MIDDLEWARE
# ─────────────────────────────────────────────────────
@app.middleware("http")
async def add_metrics(request, call_next):
    start_time = time.time()
    
    try:
        response = await call_next(request)
        process_time = time.time() - start_time
        
        http_request_duration.observe(
            process_time,
            {'method': request.method, 'endpoint': request.url.path}
        )
        http_requests_total.labels(
            method=request.method,
            endpoint=request.url.path,
            status=response.status_code
        ).inc()
        
        return response
    except Exception as e:
        http_requests_total.labels(
            method=request.method,
            endpoint=request.url.path,
            status=500
        ).inc()
        raise

# ─────────────────────────────────────────────────────
# ROTAS
# ─────────────────────────────────────────────────────

@app.get("/health")
async def health():
    """Health check endpoint"""
    logger.info("Health check requested")
    return {"status": "healthy", "service": "python-app"}

@app.get("/api/data")
async def get_data():
    """Fetch data com trace"""
    with tracer.start_as_current_span("fetch_data") as span:
        logger.info("Fetching data...")
        
        # Simular query ao BD
        with tracer.start_as_current_span("db_query") as db_span:
            db_span.set_attribute("db.operation", "SELECT")
            db_span.set_attribute("db.table", "data")
            
            await asyncio.sleep(random.uniform(0.05, 0.2))
            database_queries.labels(operation="SELECT", table="data").inc()
            
        return {
            "data": [
                {"id": 1, "value": "data1"},
                {"id": 2, "value": "data2"},
                {"id": 3, "value": "data3"},
            ]
        }

@app.post("/api/predict")
async def predict(input_data: dict):
    """ML inference endpoint"""
    with tracer.start_as_current_span("predict") as span:
        span.set_attribute("model", "ml-model-v1")
        
        logger.info(f"Running prediction with input: {input_data}")
        
        # Simular inference
        start = time.time()
        await asyncio.sleep(random.uniform(0.1, 0.5))
        duration = time.time() - start
        
        ml_inference_duration.observe(duration, {"model_name": "ml-model-v1"})
        
        return {
            "prediction": random.random(),
            "confidence": random.random(),
            "inference_time_ms": duration * 1000
        }

@app.get("/api/stats")
async def stats():
    """Return application stats"""
    with tracer.start_as_current_span("get_stats"):
        logger.info("Getting stats...")
        
        return {
            "uptime_seconds": time.time(),
            "active_spans": "N/A",
            "requests_processed": 0
        }

@app.get("/api/error")
async def error_endpoint():
    """Endpoint that raises error"""
    logger.error("Intentional error triggered")
    raise HTTPException(status_code=500, detail="Intentional error for testing")

@app.get("/metrics")
async def metrics():
    """Prometheus metrics endpoint"""
    return generate_latest(registry)

# ─────────────────────────────────────────────────────
# STARTUP
# ─────────────────────────────────────────────────────
@app.on_event("startup")
async def startup():
    logger.info("✅ Python FastAPI app started")
    logger.info("📊 Metrics available at http://localhost:8000/metrics")

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
```

**requirements.txt**:
```
fastapi==0.104.1
uvicorn==0.24.0
prometheus-client==0.19.0
opentelemetry-api==1.21.0
opentelemetry-sdk==1.21.0
opentelemetry-exporter-jaeger==1.21.0
opentelemetry-instrumentation-fastapi==0.42b0
opentelemetry-instrumentation-sqlalchemy==0.42b0
opentelemetry-instrumentation-requests==0.42b0
```

---

## 🧪 Testes por Ferramenta {#testes}

### 1️⃣ Teste de Carga (Load Testing)

```bash
# Instalar ferramenta
npm install -g apache-bench
# ou
brew install wrk

# Teste simples
ab -n 1000 -c 10 http://localhost:3001/api/users

# Teste complexo com wrk
wrk -t12 -c400 -d30s --latency http://localhost:3001/api/users
```

**O que observar no Prometheus**:
- `rate(http_requests_total[1m])` → requisições por segundo
- `histogram_quantile(0.95, http_request_duration_seconds)` → P95 latência
- `rate(http_request_duration_seconds_sum[1m]) / rate(http_request_duration_seconds_count[1m])` → latência média

---

### 2️⃣ Teste de Erros (Error Tracking)

```bash
# Trigger erro no Node.js
curl http://localhost:3001/api/error

# Trigger erro no Python
curl http://localhost:8000/api/error

# Observar em:
# - Kibana: logs com "ERROR" ou "exception"
# - Jaeger: spans com tag "error=true"
# - Prometheus: contador de erros
```

---

### 3️⃣ Teste de Latência de Banco de Dados

```bash
# Simula múltiplas queries
for i in {1..50}; do
  curl http://localhost:3001/api/users &
done
wait
```

**Observar em Jaeger**:
- Tempo da span `db_query`
- Duração total vs tempo de BD
- Se há gargalo no BD

---

### 4️⃣ Teste de Cache

```bash
# Python app
for i in {1..100}; do
  curl http://localhost:8000/api/data
  echo ""
done
```

**Observar em Prometheus**:
- `cache_hits_total` vs requisições totais
- Taxa de hit rate: `rate(cache_hits_total[5m])` / `rate(http_requests_total[5m])`

---

### 5️⃣ Teste de Throughput

```bash
# 30 segundos de requisições sustentadas
wrk -t4 -c100 -d30s http://localhost:3001/api/users

# Observar:
# - Latência cresce com carga?
# - Memória está estável?
# - CPU dentro de limites?
```

---

### 6️⃣ Teste de Trace Distribuído

```bash
# Fazer requisição que cruza serviços
curl http://localhost:3001/api/users

# Ir para Jaeger UI: http://localhost:16686
# - Procurar pelo service "nodejs-app"
# - Clicar na trace
# - Ver:
#   - Todas as spans (operações)
#   - Duração de cada uma
#   - Relação parent-child
```

---

### 7️⃣ Teste de Memory Leak

```bash
# Script para incrementar memória
while true; do
  curl http://localhost:3001/api/users
  sleep 0.1
done

# Observar em Grafana:
# - process_resident_memory_bytes
# - Se cresce indefinidamente = memory leak
# - Esperar 10-15 minutos de teste
```

---

### 8️⃣ Teste de Log Aggregation

```bash
# Gerar logs
for i in {1..100}; do
  curl http://localhost:8000/api/data
done

# Em Kibana (http://localhost:5601):
# 1. Create index pattern: logs-*
# 2. Discover → See logs
# 3. Filter by level: ERROR
# 4. View traces com correlation IDs
```

---

## 👁️ O Que Observar {#observação}

### Painel Prometheus

#### Métricas Críticas:
```promql
# Taxa de erro
rate(http_requests_total{status_code="5xx"}[5m])

# Latência P99
histogram_quantile(0.99, rate(http_request_duration_seconds_bucket[5m]))

# Taxa de requisição
rate(http_requests_total[5m])

# Saturation (percentual)
process_resident_memory_bytes / (1024*1024*1024)

# Duração média de BD
rate(database_query_duration_seconds_sum[5m]) / rate(database_query_duration_seconds_count[5m])
```

### Painel Grafana

Configurar dashboard com:
1. **Taxa de Requisição** (http_requests_total)
2. **Latência P50/P95/P99** (histograma)
3. **Taxa de Erro** (status_code=5xx)
4. **Memória** (process_resident_memory_bytes)
5. **CPU** (process_cpu_seconds_total)
6. **Goroutines/Threads** (process_open_fds)

### Logs (Kibana)

Procurar por:
```json
// Logs com erro
{ "level": "ERROR" }

// Por serviço
{ "service": "nodejs-app" }

// Com trace_id (correlação)
{ "trace_id": "abc123*" }

// Lento (latência > 1s)
{ "duration_ms": { "gte": 1000 } }
```

### Traces (Jaeger)

1. **Find Traces**:
   - Service: `nodejs-app`
   - Operation: `GET /api/users`
   - Min Duration: 500ms

2. **Analizar**:
   - Quantas spans?
   - Qual operação é mais lenta?
   - Há spans em paralelo?
   - Tags adicionadas?

3. **Procurar Anomalias**:
   - Duração outlier
   - Spans falhadas
   - Erros dentro de spans

---

## 🔍 Queries PromQL Úteis {#promql}

```promql
# SLOs - Disponibilidade
100 * (1 - (rate(http_requests_total{status_code="5xx"}[5m]) / rate(http_requests_total[5m])))

# Golden Signals - Latência
histogram_quantile(0.99, rate(http_request_duration_seconds_bucket[5m]))

# Golden Signals - Saturação
process_resident_memory_bytes / 1073741824

# Taxa de mudança
increase(http_requests_total[1h])

# Comparar períodos
rate(http_requests_total[5m]) vs rate(http_requests_total[5m] offset 1h)

# Detectar anomalia
abs(rate(http_requests_total[5m]) - avg_over_time(rate(http_requests_total[5m])[1h:])) > 2 * stddev_over_time(rate(http_requests_total[5m])[1h:])
```

---

## 🐛 Troubleshooting {#troubleshooting}

### Problema: Prometheus não scrapa métricas

```bash
# Verificar config
docker-compose logs prometheus | grep "ERROR"

# Acessar status
curl http://localhost:9090/api/v1/targets

# Procurar por "DOWN"
```

### Problema: Jaeger não recebe spans

```bash
# Verificar se app envia para porta 6831
docker-compose logs nodejs-app | grep jaeger

# Testar conectividade
nc -zv jaeger 6831

# Habilitar logs em debug
export DEBUG=jaeger*
```

### Problema: Elasticsearch não indexa logs

```bash
# Verificar índices
curl -X GET "localhost:9200/_cat/indices?v"

# Verificar mapping
curl -X GET "localhost:9200/logs-app-*/_mapping"

# Ver logs do Elasticsearch
docker-compose logs elasticsearch
```

### Problema: Alto uso de memória

```bash
# Verificar qual container
docker stats

# Para Prometheus: aumentar retention
# Em prometheus.yml:
#   --storage.tsdb.retention.time=7d

# Para Elasticsearch: aumentar heap
# Em docker-compose:
#   environment:
#     - "ES_JAVA_OPTS=-Xms512m -Xmx512m"
```

---

## 📚 Próximos Passos

1. **Alerting**: Configurar AlertManager para disparar alerts em Slack/PagerDuty
2. **SLO/SLI**: Definir Service Level Objectives
3. **Recording Rules**: Pré-computar queries pesadas
4. **Custom Metrics**: Adicionar métricas de negócio
5. **Chaos Engineering**: Injetar falhas com Chaos Mesh
6. **Correlation**: Usar trace_id em todos os logs

---

## 🔗 Referências

- [Prometheus Documentation](https://prometheus.io/docs/)
- [Grafana Dashboards](https://grafana.com/grafana/dashboards/)
- [Jaeger Tracing](https://www.jaegertracing.io/)
- [Elasticsearch Guide](https://www.elastic.co/guide/en/elasticsearch/reference/)
- [OpenTelemetry](https://opentelemetry.io/)

---

**Criado por**: SRE Team  
**Última atualização**: Jan 2024  
**Status**: ✅ Pronto para produção
