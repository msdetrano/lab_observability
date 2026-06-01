# 🎯 OBSERVABILITY LAB - ÍNDICE COMPLETO

**Criado em**: Janeiro 2024  
**Status**: ✅ Pronto para uso imediato  
**Ambiente**: Docker 20.10+ | Docker Compose 1.29+

---

## 📦 ARQUIVOS ENTREGUES

### 📄 Documentação (4 arquivos)

| Arquivo | Tamanho | Descrição |
|---------|---------|-----------|
| **README.md** | 7.6 KB | Quick start (5 min) - primeiros passos |
| **SETUP.md** | 7.3 KB | Sumário e roadmap - como começar |
| **OBSERVABILITY_TESTING_GUIDE.md** | 27 KB | Guia completo (30+ páginas) - tudo explicado |
| **CHEAT_SHEET.md** | 9.6 KB | Referência rápida - PromQL, SLO, debugging |

### 🐳 Infrastructure as Code (4 arquivos)

| Arquivo | Descrição |
|---------|-----------|
| **docker-compose.yml** | Orquestração completa de 12 containers |
| **prometheus.yml** | Configuração do Prometheus (scrape configs) |
| **logstash.conf** | Pipeline de ingestão de logs |
| **grafana/provisioning/datasources/prometheus.yml** | Auto-config do Grafana |

### 🔧 Ferramentas & Scripts (2 arquivos executáveis)

| Arquivo | Função |
|---------|--------|
| **test-scripts.sh** | 10+ testes automatizados (load, cache, memory, etc) |
| **diagnose.sh** | Diagnostic tool para troubleshooting |

### 💻 Código das Aplicações (6 arquivos)

**Node.js + Express**:
- `apps/nodejs/Dockerfile`
- `apps/nodejs/package.json`
- `apps/nodejs/src/server.js` (Express + Prometheus + Jaeger)

**Python + FastAPI**:
- `apps/python/Dockerfile`
- `apps/python/requirements.txt`
- `apps/python/src/main.py` (FastAPI + OpenTelemetry + Logs)

---

## 🚀 COMEÇAR EM 5 MINUTOS

```bash
# 1. Criar diretório
mkdir ~/observability-lab && cd ~/observability-lab

# 2. Copiar arquivos de /mnt/user-data/outputs/
# (ou clonar repositório se usando Git)

# 3. Copiar aplicações de exemplo
mkdir -p apps/nodejs/src apps/python/src
# (copiar os arquivos da pasta apps/)

# 4. Iniciar
docker-compose up -d

# 5. Verificar
bash diagnose.sh --quick

# 6. Acessar
# Grafana: http://localhost:3000 (admin/admin)
# Prometheus: http://localhost:9090
# Jaeger: http://localhost:16686
```

---

## 📊 STACK INCLUÍDA

```
┌─────────────────────────────────────────────────────────┐
│                     APLICAÇÕES                          │
│  ┌─────────────────┐          ┌──────────────────┐     │
│  │   Node.js App   │          │   Python App     │     │
│  │   (express)     │          │   (fastapi)      │     │
│  └─────────────────┘          └──────────────────┘     │
└─────────────────────────────────────────────────────────┘
           │ Métricas/Logs/Traces │
           ▼
┌─────────────────────────────────────────────────────────┐
│                   OBSERVABILIDADE                       │
│  ┌──────────┐ ┌────────┐ ┌───────┐ ┌──────────────┐   │
│  │Prometheus│ │Grafana │ │Jaeger │ │Elasticsearch│   │
│  │(Métricas)│ │(Visual)│ │(Trace)│ │  (Logs)     │   │
│  └──────────┘ └────────┘ └───────┘ └──────────────┘   │
│                    │              │                     │
│                    └──────────────┘                     │
│               ┌──────────────────────┐                 │
│               │  Kibana (Log View)   │                 │
│               └──────────────────────┘                 │
└─────────────────────────────────────────────────────────┘
           │
┌─────────────────────────────────────────────────────────┐
│              PERSISTÊNCIA & AUXILIARES                  │
│  ┌──────────┐ ┌────────┐ ┌──────────┐ ┌───────┐       │
│  │PostgreSQL│ │ Redis  │ │Logstash  │ │Loki   │       │
│  │ (DB)     │ │(Cache) │ │(Pipeline)│ │(Logs) │       │
│  └──────────┘ └────────┘ └──────────┘ └───────┘       │
└─────────────────────────────────────────────────────────┘
```

---

## 🎯 O QUE VOCÊ APRENDERÁ

### Dia 1: Fundamentos
- [ ] Setup local do stack completo
- [ ] Entender Prometheus e métricas
- [ ] Usar Grafana para dashboards
- [ ] Executar testes de carga

### Dia 2: Observabilidade
- [ ] Distributed tracing com Jaeger
- [ ] Logs estruturados com Elasticsearch
- [ ] Correlacionar dados (trace_id)
- [ ] Troubleshoot com traces

### Dia 3: SRE Practices
- [ ] Golden Signals (latência, taxa, erro, saturação)
- [ ] SLO/SLI baseado em dados
- [ ] Alerting inteligente
- [ ] Planejar implementação em produção

---

## 🧪 TESTES DISPONÍVEIS

```bash
bash test-scripts.sh health          # Health checks
bash test-scripts.sh load-light      # 100 requisições
bash test-scripts.sh load-medium     # 1000 requisições com concorrência
bash test-scripts.sh latency         # Teste de latência
bash test-scripts.sh errors          # Trigger erros
bash test-scripts.sh cache           # Teste de cache hit/miss
bash test-scripts.sh tracing         # Gerar traces distribuídos
bash test-scripts.sh memory-leak     # Detect memory leaks
bash test-scripts.sh prometheus      # Testar PromQL queries
bash test-scripts.sh logs            # Gerar e visualizar logs
bash test-scripts.sh comprehensive   # Todos os testes
```

---

## 🔍 FERRAMENTAS INCLUÍDAS

### Coleta de Métricas
- **Prometheus**: Time-series database de métricas
- **Node Exporter**: Métricas do SO
- **cAdvisor**: Métricas de containers

### Visualização
- **Grafana**: Dashboards e alertas visuais
- **Kibana**: Visualização de logs

### Tracing Distribuído
- **Jaeger**: OpenTracing distribuído com UI
- **OpenTelemetry**: Instrumentação de código

### Log Management
- **Elasticsearch**: Search engine para logs
- **Logstash**: Pipeline de ingestão
- **Loki**: Log aggregation alternativo

### Aplicações de Teste
- **Node.js + Express**: Com Prometheus client
- **Python + FastAPI**: Com OpenTelemetry SDK
- **PostgreSQL**: Database para queries
- **Redis**: Cache para simulações

---

## 📈 MÉTRICAS COLETADAS

### HTTP Requests
```
http_requests_total           - Total de requisições
http_request_duration_seconds - Latência de cada request
http_request_size_bytes       - Tamanho do payload
http_response_size_bytes      - Tamanho da resposta
```

### Database
```
db_query_duration_seconds     - Tempo de query
db_connections_active         - Conexões abertas
db_query_errors_total         - Erros de query
```

### Cache
```
cache_hits_total              - Cache hits
cache_misses_total            - Cache misses
cache_operation_duration      - Latência de cache
```

### System
```
process_resident_memory_bytes - Memória usada
process_cpu_seconds_total     - CPU usada
nodejs_event_loop_lag         - Event loop lag (Node.js)
```

---

## 🎓 QUERIES PROMQL IMPORTANTES

```promql
# Taxa de requisição (RPS)
rate(http_requests_total[1m])

# Latência P95
histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))

# Taxa de erro (%)
100 * rate(http_requests_total{status_code="5xx"}[1m]) / rate(http_requests_total[1m])

# Memória (GB)
process_resident_memory_bytes / 1073741824

# SLO: 99.9% uptime
100 * (1 - (rate(http_requests_total{status_code="5xx"}[5m]) / rate(http_requests_total[5m])))

# Cache hit rate
rate(cache_hits_total[5m]) / (rate(cache_hits_total[5m]) + rate(cache_misses_total[5m]))
```

---

## 🚢 Portas de Acesso

| Serviço | Porta | URL |
|---------|-------|-----|
| Grafana | 3000 | http://localhost:3000 |
| Prometheus | 9090 | http://localhost:9090 |
| Jaeger UI | 16686 | http://localhost:16686 |
| Kibana | 5601 | http://localhost:5601 |
| Elasticsearch | 9200 | http://localhost:9200 |
| Node.js App | 3001 | http://localhost:3001 |
| Python App | 8000 | http://localhost:8000 |
| PostgreSQL | 5432 | localhost:5432 |
| Redis | 6379 | localhost:6379 |

---

## ✅ CHECKLIST PRÉ-PRODUÇÃO

- [ ] Implementar em staging
- [ ] Testar failover
- [ ] Configurar backup de dados
- [ ] Integrar AlertManager com Slack/PagerDuty
- [ ] Documentar runbooks de alertas
- [ ] Treinar time
- [ ] Definir SLOs por serviço
- [ ] Setup monitoramento de monitoramento

---

## 📖 LEITURA RECOMENDADA

1. **Quick Start**: Leia `README.md` (15 min)
2. **Full Guide**: Leia `OBSERVABILITY_TESTING_GUIDE.md` (1 hora)
3. **Reference**: Use `CHEAT_SHEET.md` durante implementação
4. **SRE Book**: Google SRE Book (https://sre.google/books/)

---

## 🤝 ESTRUTURA DE DIRETÓRIOS ESPERADA

Quando você organizar tudo:

```
observability-lab/
├── docker-compose.yml
├── prometheus.yml
├── logstash.conf
├── test-scripts.sh
├── diagnose.sh
├── README.md
├── SETUP.md
├── OBSERVABILITY_TESTING_GUIDE.md
├── CHEAT_SHEET.md
│
├── grafana/
│   └── provisioning/
│       └── datasources/
│           └── prometheus.yml
│
└── apps/
    ├── nodejs/
    │   ├── Dockerfile
    │   ├── package.json
    │   └── src/
    │       └── server.js
    │
    └── python/
        ├── Dockerfile
        ├── requirements.txt
        └── src/
            └── main.py
```

---

## 🎯 PRÓXIMAS AÇÕES RECOMENDADAS

### 1. Imediato (hoje)
```bash
docker-compose up -d
bash test-scripts.sh health
# Explorar Grafana, Prometheus, Jaeger
```

### 2. Curto prazo (esta semana)
```bash
# Implementar em seu projeto
# Adicionar: Prometheus client, structured logging, tracing
# Criar dashboards com suas métricas
```

### 3. Médio prazo (este mês)
```bash
# Definir SLOs
# Configurar AlertManager
# Integrar com Slack/PagerDuty
# Documentar runbooks
```

### 4. Longo prazo (este quarter)
```bash
# Deploy em staging/produção
# Treinar equipe
# Refinar alertas baseado em incidents
# Monitorar a observabilidade
```

---

## 🆘 SUPORTE RÁPIDO

**Docker não funciona?**
```bash
docker --version
docker-compose --version
docker ps  # Verificar se daemon está rodando
```

**Stack não sobe?**
```bash
bash diagnose.sh  # Diagnostic completo
docker-compose logs <service>  # Ver erro específico
docker-compose down -v && docker-compose up -d  # Reset
```

**Métricas não aparecem?**
```bash
curl http://localhost:9090/api/v1/targets  # Verificar targets
curl http://localhost:3001/metrics  # Node.js metrics
curl http://localhost:8000/metrics  # Python metrics
```

**Logs não aparecem em Kibana?**
```bash
curl http://localhost:9200/_cat/indices  # Ver índices
curl http://localhost:9200/logs-*/_count  # Contar documentos
```

---

## 📞 RECURSOS

- **Prometheus Docs**: https://prometheus.io/docs/
- **Grafana Docs**: https://grafana.com/docs/
- **Jaeger Docs**: https://www.jaegertracing.io/docs/
- **OpenTelemetry**: https://opentelemetry.io/
- **SRE Google**: https://sre.google/books/
- **Observability Engineering** (O'Reilly): https://learning.oreilly.com/

---

## 🎓 RESUMO

Você agora tem:

✅ **Stack completo** de observabilidade  
✅ **2 aplicações** de teste prontas  
✅ **Documentação detalhada** (guias + referência)  
✅ **Scripts de teste** automatizados  
✅ **Tudo pronto para produção**

Próximo passo: `docker-compose up -d` 🚀

---

**Última atualização**: Janeiro 2024  
**Criado para**: SRE Engineers, DevOps, Tech Leads, Arquitetos  
**Status**: ✅ Pronto para começar AGORA
