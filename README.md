# 🚀 Observability Lab - Setup Rápido

Ambiente de teste completo com Docker para aprender observabilidade, métricas, logs e tracing.

## ⚡ Quick Start (5 minutos)

### 1. Pré-requisitos
```bash
docker --version       # >= 20.10
docker-compose --version  # >= 1.29
```

### 2. Clonar e iniciar
```bash
# Criar diretório de trabalho
mkdir -p observability-lab
cd observability-lab

# Copiar todos os arquivos para o diretório:
# - docker-compose.yml
# - prometheus.yml
# - apps/nodejs/ (Dockerfile, package.json, src/server.js)
# - apps/python/ (Dockerfile, requirements.txt, src/main.py)
# - test-scripts.sh

# Iniciar stack
docker-compose up -d

# Aguardar inicialização (2-3 minutos)
docker-compose logs -f
```

### 3. Verificar saúde
```bash
bash test-scripts.sh health
```

### 4. Acessar dashboards
- **Grafana**: http://localhost:3000 (admin/admin)
- **Prometheus**: http://localhost:9090
- **Jaeger**: http://localhost:16686
- **Kibana**: http://localhost:5601
- **Node.js App**: http://localhost:3001/health
- **Python App**: http://localhost:8000/health

---

## 🧪 Testes Disponíveis

```bash
# Ver status dos serviços
docker-compose ps

# Teste de carga leve
bash test-scripts.sh load-light

# Teste de latência
bash test-scripts.sh latency

# Trigger erros
bash test-scripts.sh errors

# Teste de cache
bash test-scripts.sh cache

# Testes completos
bash test-scripts.sh comprehensive
```

---

## 📊 Primeiros Passos no Grafana

### 1. Login
- URL: http://localhost:3000
- Usuário: `admin`
- Senha: `admin`

### 2. Adicionar Data Source (Prometheus)
```
Configuration > Data Sources > Add Data Source > Prometheus
URL: http://prometheus:9090
Save & Test
```

### 3. Criar Dashboard
```
Create > Dashboard > Add Panel > Prometheus

Queries úteis:
  • Rate de requisição: rate(http_requests_total[1m])
  • Latência P95: histogram_quantile(0.95, http_request_duration_seconds)
  • Taxa de erro: rate(http_requests_total{status_code="5xx"}[1m])
  • Memória: process_resident_memory_bytes
```

---

## 🔍 Prometheus Queries

### Métricas Principais
```promql
# Taxa de requisição por segundo
rate(http_requests_total[1m])

# Latência - P50
histogram_quantile(0.50, http_request_duration_seconds)

# Latência - P95
histogram_quantile(0.95, http_request_duration_seconds)

# Latência - P99
histogram_quantile(0.99, http_request_duration_seconds)

# Taxa de erro
rate(http_requests_total{status_code="5xx"}[1m]) / rate(http_requests_total[1m])

# Memória (em GB)
process_resident_memory_bytes / 1073741824

# Cache hit rate
rate(cache_hits_total[5m]) / (rate(cache_hits_total[5m]) + rate(cache_misses_total[5m]))

# Duração média de query ao BD
rate(db_query_duration_seconds_sum[5m]) / rate(db_query_duration_seconds_count[5m])
```

---

## 🕵️ Jaeger (Distributed Tracing)

1. Abrir: http://localhost:16686

2. Selecionar service:
   - `nodejs-app` - aplicação Node.js
   - `python-app` - aplicação Python

3. Procurar por traces:
   - Operation: `GET /api/users`
   - Min Duration: deixar vazio ou `100ms`

4. Analisar trace:
   - Duração total
   - Spans individuais
   - Relação entre operações
   - Tags e logs

---

## 📝 Kibana (Logs)

1. Abrir: http://localhost:5601

2. Criar index pattern:
   - Stack Management > Index Patterns > Create
   - Index pattern: `logs-*`
   - Timestamp: `@timestamp` ou `timestamp`

3. Discoverer:
   - Analytics > Discover
   - Filtrar por:
     - `level: ERROR` (apenas erros)
     - `service: nodejs-app` (por serviço)
     - `trace_id: *` (por trace)

4. Dashboard:
   - Analytics > Dashboard > Create
   - Adicionar visualizações de logs

---

## 🛑 Parar stack

```bash
# Parar todos os containers
docker-compose down

# Parar e remover volumes (limpar dados)
docker-compose down -v
```

---

## 🐛 Troubleshooting

### Erro: "Cannot connect to Docker daemon"
```bash
# Iniciar Docker
sudo systemctl start docker
# ou no Mac
open /Applications/Docker.app
```

### Prometheus não scrapa métricas
```bash
# Verificar logs
docker-compose logs prometheus

# Acessar targets
curl http://localhost:9090/api/v1/targets

# Procurar por "DOWN"
```

### Python app falha na inicialização
```bash
# Verificar logs detalhados
docker-compose logs python-app

# Reconstruir imagem
docker-compose build --no-cache python-app
docker-compose up -d
```

### Elasticsearch não inicia
```bash
# Aumentar limite de memória
docker-compose down
# Editar docker-compose.yml e aumentar ES_JAVA_OPTS
docker-compose up -d
```

---

## 📚 Arquivos Principais

```
observability-lab/
├── docker-compose.yml          # Orquestração de containers
├── prometheus.yml               # Config do Prometheus
├── test-scripts.sh             # Scripts de teste
├── OBSERVABILITY_TESTING_GUIDE.md  # Guia completo (este arquivo)
└── apps/
    ├── nodejs/
    │   ├── Dockerfile
    │   ├── package.json
    │   └── src/server.js
    └── python/
        ├── Dockerfile
        ├── requirements.txt
        └── src/main.py
```

---

## 🎯 O Que Testar

### 1. **Observabilidade de Requisições**
```bash
bash test-scripts.sh load-light
# Ver em Grafana: http_requests_total, latência
# Ver em Jaeger: traces das requisições
```

### 2. **Tratamento de Erros**
```bash
bash test-scripts.sh errors
# Ver em Kibana: logs com ERROR
# Ver em Jaeger: spans marcadas com erro
# Ver em Prometheus: taxa de erro
```

### 3. **Latência**
```bash
bash test-scripts.sh latency
# Ver em Prometheus: latência em diferentes percentis
# Ver em Jaeger: duração de cada operação
```

### 4. **Cache Hit/Miss**
```bash
bash test-scripts.sh cache
# Ver em Prometheus: cache_hits_total vs cache_misses_total
# Calcular hit rate em Grafana
```

### 5. **Memory Leak**
```bash
bash test-scripts.sh memory-leak
# Monitorar em Grafana por 5 minutos
# Ver se memória cresce continuamente
```

---

## 💡 Exemplos de Uso Real

### Monitorar SLA (99.9% uptime)
```promql
100 * (1 - (rate(http_requests_total{status_code="5xx"}[5m]) / rate(http_requests_total[5m])))
```

### Detectar anomalias de latência
```promql
abs(rate(http_request_duration_seconds_sum[5m]) / rate(http_request_duration_seconds_count[5m]) - avg_over_time((rate(http_request_duration_seconds_sum[5m]) / rate(http_request_duration_seconds_count[5m]))[1h:])) > 2 * stddev_over_time((rate(http_request_duration_seconds_sum[5m]) / rate(http_request_duration_seconds_count[5m]))[1h:])
```

### Análise de Golden Signals
```
Latência:  histogram_quantile(0.99, http_request_duration_seconds)
Taxa:      rate(http_requests_total[1m])
Erros:     rate(http_requests_total{status_code="5xx"}[1m])
Saturação: process_resident_memory_bytes / 1073741824
```

---

## 🚀 Próximos Passos

1. **Criar Alerts**: AlertManager + Slack integration
2. **SLO/SLI**: Definir Service Level Objectives
3. **Correlação**: Usar trace_id em logs e metrics
4. **Custom Metrics**: Adicionar métricas de negócio
5. **Chaos Testing**: Injetar falhas com Chaos Monkey
6. **Histórico**: Aumentar retention do Prometheus
7. **Backup**: Configurar backup de dados

---

## 📖 Documentação Completa

Veja `OBSERVABILITY_TESTING_GUIDE.md` para:
- Descrição detalhada de cada ferramenta
- Configurações avançadas
- Troubleshooting completo
- Práticas recomendadas

---

## 🤝 Suporte

Se encontrar problemas:
1. Verifique os logs: `docker-compose logs <service>`
2. Consulte Troubleshooting
3. Verifique a saúde: `bash test-scripts.sh health`

---

**Criado para**: SRE Engineers, DevOps, Arquitetos  
**Última atualização**: Janeiro 2024  
**Status**: ✅ Pronto para produção
