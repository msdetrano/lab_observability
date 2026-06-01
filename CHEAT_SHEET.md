# 📋 Observability Cheat Sheet

Referência rápida para conceitos, ferramentas e práticas de observabilidade.

---

## 🎯 Os 3 Pilares da Observabilidade

### 1. **Metrics** (Métricas)
Dados numéricos agregados que mudam ao longo do tempo.

**Tipos**:
- **Counter**: Valor que apenas cresce (ex: total de requisições)
- **Gauge**: Valor que pode subir e descer (ex: memória atual)
- **Histogram**: Distribuição de valores em buckets (ex: latência)

**Exemplos**:
```
http_requests_total{method="GET", path="/api/users"} = 15342
process_resident_memory_bytes = 524288000  (500MB)
http_request_duration_seconds_bucket{le="0.5"} = 8932  (8932 requests < 500ms)
```

---

### 2. **Logs** (Registros)
Eventos estruturados com contexto de o que aconteceu.

**Níveis de severidade**:
- DEBUG: Informação detalhada para diagnóstico
- INFO: Eventos normais (requisição completada, startup)
- WARN: Situação anormal mas não crítica (conexão lenta)
- ERROR: Erro que precisa atenção (falha de BD)
- FATAL: Sistema não pode continuar

**Exemplo**:
```json
{
  "timestamp": "2024-01-15T10:30:45.123Z",
  "level": "ERROR",
  "service": "nodejs-app",
  "message": "Database connection failed",
  "trace_id": "abc123def456",
  "duration_ms": 5000,
  "user_id": "user_456"
}
```

---

### 3. **Traces** (Rastreamento)
Caminho completo de uma requisição através de múltiplos serviços.

**Conceitos**:
- **Trace**: Requisição completa de início a fim
- **Span**: Uma operação dentro de um trace
- **Trace ID**: Identificador único da requisição
- **Span ID**: Identificador único da operação
- **Parent Span**: Span que chamou esta operação

**Exemplo**:
```
GET /api/users (trace_id=xyz)
├─ authenticate (span_id=001, duration=50ms)
├─ query_database (span_id=002, duration=150ms)
│  ├─ connect (span_id=003, duration=30ms)
│  └─ execute (span_id=004, duration=120ms)
└─ serialize_response (span_id=005, duration=10ms)
Total: 210ms
```

---

## 🔢 Golden Signals (Sinais de Ouro)

Quatro sinais que indicam saúde de um serviço:

### 1. **Latência** (Tempo de resposta)
```promql
# P95 - 95% das requisições respondem em menos de X segundos
histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))

# P99 - 99% das requisições respondem em menos de X segundos
histogram_quantile(0.99, rate(http_request_duration_seconds_bucket[5m]))
```

**O que observar**:
- Aumento brusco = gargalo
- Crescimento lento = degradação
- Varição alta = instabilidade

### 2. **Taxa** (Throughput)
```promql
# Requisições por segundo
rate(http_requests_total[1m])

# Requisições por minuto
rate(http_requests_total[5m]) * 60
```

**O que observar**:
- Queda de taxa = problema (menos requisições chegando)
- Aumento = crescimento de carga

### 3. **Erros** (Taxa de falha)
```promql
# Taxa absoluta de erros
rate(http_requests_total{status_code="5xx"}[1m])

# Taxa relativa (% de erros)
100 * (
  rate(http_requests_total{status_code="5xx"}[1m]) 
  / 
  rate(http_requests_total[1m])
)
```

**O que observar**:
- Qualquer erro > 0.1% requer investigação
- SLA típico: < 0.01% erros

### 4. **Saturação** (Capacidade usada)
```promql
# Memória (%)
100 * (process_resident_memory_bytes / 1073741824) / 8

# CPU (%)
rate(process_cpu_seconds_total[1m]) * 100

# Disk I/O
rate(node_disk_io_time_seconds_total[1m]) * 100
```

**O que observar**:
- > 70% = preocupação
- > 90% = crítico

---

## 📊 Prometheus PromQL - Queries Úteis

### Taxa de Requisição
```promql
# RPS (requests per second)
rate(http_requests_total[1m])

# RPM (requests per minute)
rate(http_requests_total[1m]) * 60

# Requests com erro por segundo
rate(http_requests_total{status_code=~"5.."}[1m])
```

### Latência
```promql
# Latência P50 (mediana)
histogram_quantile(0.50, rate(http_request_duration_seconds_bucket[5m]))

# Latência P95
histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))

# Latência P99
histogram_quantile(0.99, rate(http_request_duration_seconds_bucket[5m]))

# Latência máxima (cuidado: pode ser outlier)
max(http_request_duration_seconds_bucket)
```

### Taxa de Erro
```promql
# Error rate (%)
100 * (
  sum(rate(http_requests_total{status_code=~"5.."}[1m]))
  /
  sum(rate(http_requests_total[1m]))
)

# Por endpoint
sum(rate(http_requests_total{status_code=~"5.."}[1m])) by (endpoint)
```

### Memória
```promql
# Memória em MB
process_resident_memory_bytes / 1048576

# Memória em GB
process_resident_memory_bytes / 1073741824

# % da heap
process_resident_memory_bytes / process_virtual_memory_max_bytes * 100
```

### Database
```promql
# Query duration
rate(db_query_duration_seconds_sum[5m]) / rate(db_query_duration_seconds_count[5m])

# Query errors
rate(db_query_errors_total[1m])

# Conexões ativas
db_connections_active
```

---

## 🎯 SLO / SLI - Service Level Objectives

### Exemplo: 99.9% Uptime (SLO)

```promql
# SLI: Availability
100 * (1 - (
  sum(rate(http_requests_total{status_code="5xx"}[5m]))
  /
  sum(rate(http_requests_total[5m]))
))

# Target: >= 99.9%
# Significa: máx 43.2 minutos de downtime por mês
```

### Exemplo: P99 Latência < 500ms (SLO)

```promql
# SLI: Latency
histogram_quantile(0.99, rate(http_request_duration_seconds_bucket[5m]))

# Target: < 0.5 segundos
```

---

## 🔔 Alerting - Quando Alertar?

```promql
# CRITICAL: Error rate > 5%
alert: HighErrorRate
expr: |
  100 * (sum(rate(http_requests_total{status_code="5xx"}[5m]))
         / sum(rate(http_requests_total[5m]))) > 5
for: 1m
labels:
  severity: critical

# WARNING: Latência P95 > 1s
alert: HighLatency
expr: |
  histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m])) > 1
for: 5m
labels:
  severity: warning

# WARNING: Memória > 80%
alert: HighMemory
expr: |
  (process_resident_memory_bytes / 1073741824) > 0.8 * 8
for: 10m
labels:
  severity: warning
```

---

## 🔍 Debugging com Traces

### 1. Encontrar Trace Lento
```
Jaeger UI:
1. Service: nodejs-app
2. Min Duration: 1000ms
3. Procurar spans com duration > 500ms
```

### 2. Correlacionar com Logs
```
# Pegue o trace_id de um trace lento em Jaeger
trace_id = "abc123def456"

# Procure em Kibana:
{
  trace_id: "abc123def456",
  level: "ERROR" OR level: "WARN"
}
```

### 3. Usar Baggage (Contexto)
```javascript
// Node.js
span.setBaggageItem("user_id", userId);

// Em outro serviço
const userId = span.getBaggageItem("user_id");
```

---

## 📈 Padrões de Degradação

### Memory Leak
```
Sinal: process_resident_memory_bytes cresce continuamente
Duração: horas
Ação: restart (curto prazo) + fix (longo prazo)
```

### Resource Saturation
```
Sinal: CPU/Memória atinge 90%+
Duração: minutos
Ação: scale horizontalmente (mais replicas)
```

### Cascading Failure
```
Sinal: Latência cresce, depois timeout, depois erro
Duração: segundos para minutos
Ação: circuit breaker + rate limiting
```

### Thrashing
```
Sinal: Taxa de requisição alta mas throughput baixo
Duração: segundos
Ação: throttle incoming requests
```

---

## 🛠️ Ferramentas Principais

| Ferramenta | Função | Use quando |
|-----------|--------|-----------|
| **Prometheus** | Coletar métricas | Precisa de dados numéricos agregados |
| **Grafana** | Visualizar métricas | Precisa de dashboards em tempo real |
| **Jaeger** | Rastrear requisições | Precisa entender fluxo entre serviços |
| **Elasticsearch** | Indexar logs | Precisa buscar logs por conteúdo |
| **Kibana** | Visualizar logs | Precisa explorar logs estruturados |
| **AlertManager** | Disparar alertas | Precisa notificar times |

---

## 🚀 Quick Wins - Implementação Rápida

### 1. Adicionar REQUEST_ID
```javascript
// Node.js - middleware
app.use((req, res, next) => {
  req.id = require('uuid').v4();
  res.setHeader('X-Request-ID', req.id);
  next();
});
```

### 2. Estruturar Logs
```javascript
logger.info({
  message: 'user_login',
  user_id: 123,
  trace_id: req.id,
  duration_ms: 45
});
```

### 3. Adicionar Métricas Básicas
```javascript
const http_requests_total = new Counter(...);
app.use((req, res, next) => {
  res.on('finish', () => {
    http_requests_total.inc({ method: req.method, status: res.statusCode });
  });
  next();
});
```

### 4. Habilitar Traces
```javascript
// Adicionar header X-Trace-ID a requests
const traceId = req.headers['x-trace-id'] || uuid.v4();
```

---

## ⚠️ Armadilhas Comuns

### ❌ Não Correlacionar Dados
- Problema: Trace ID diferente em logs vs traces vs métricas
- Solução: Usar mesmo ID em todos

### ❌ Colecionar Demais Dados
- Problema: Prometheus/Elasticsearch ficam lentos
- Solução: Ser seletivo em tags/labels (max 10)

### ❌ Alertas Não Acionáveis
- Problema: Alerta dispara mas não sabem o que fazer
- Solução: Alerta = rota clear para ação/debugging

### ❌ Ignorar Percentis Altos
- Problema: P50 normal mas P99 alto = usuários sofrem
- Solução: Monitorar P95/P99 sempre

### ❌ Não Testar Falhas
- Problema: Descobrir em produção que observabilidade quebra com erro
- Solução: Simular erros regularmente

---

## 📝 Checklist de Implementação

- [ ] Adicionar Request ID em todos requests
- [ ] Estruturar logs em JSON
- [ ] Coletar 3 métricas básicas (taxa, latência, erro)
- [ ] Ativar distributed tracing
- [ ] Criar dashboard com Golden Signals
- [ ] Definir SLO/SLI
- [ ] Configurar alertas para SLO breaches
- [ ] Correlacionar trace_id em logs/metrics/traces
- [ ] Testar com load test
- [ ] Documentar runbooks para alertas

---

## 🔗 Referências

- **Prometheus**: https://prometheus.io/docs/
- **Grafana**: https://grafana.com/docs/
- **Jaeger**: https://www.jaegertracing.io/docs/
- **OpenTelemetry**: https://opentelemetry.io/docs/
- **SRE Book**: https://sre.google/books/
- **Observable**: https://observable.com/
