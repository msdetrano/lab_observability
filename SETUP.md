## 📦 OBSERVABILITY LAB COMPLETO - SUMÁRIO

Você recebeu um **ambiente de teste profissional** com Prometheus, Grafana, Jaeger, ELK Stack e 2 aplicações de exemplo.

---

## 📂 Arquivos Criados

```
observability-lab/
│
├── 📖 DOCUMENTAÇÃO
│   ├── README.md                          (Quick start + primeiros passos)
│   ├── OBSERVABILITY_TESTING_GUIDE.md     (Guia completo 30+ páginas)
│   ├── CHEAT_SHEET.md                     (Referência rápida PromQL, conceitos)
│   └── SETUP.md                           (Este arquivo)
│
├── 🐳 DOCKER & INFRASTRUCTURE
│   ├── docker-compose.yml                 (Orquestração completa)
│   ├── prometheus.yml                     (Config do Prometheus)
│   ├── logstash.conf                      (Pipeline de logs)
│   └── grafana/provisioning/datasources/  (Auto-config Grafana)
│
├── 🔧 SCRIPTS
│   ├── test-scripts.sh                    (Testes automatizados)
│   └── diagnose.sh                        (Troubleshooting rápido)
│
└── 💻 APLICAÇÕES DE EXEMPLO
    ├── apps/nodejs/
    │   ├── Dockerfile
    │   ├── package.json
    │   └── src/server.js                  (Express + Prometheus + Jaeger)
    │
    └── apps/python/
        ├── Dockerfile
        ├── requirements.txt
        └── src/main.py                    (FastAPI + OpenTelemetry + Logs)
```

---

## 🚀 COMEÇAR EM 5 MINUTOS

### 1. Crie o diretório
```bash
mkdir -p ~/observability-lab
cd ~/observability-lab
```

### 2. Copie todos os arquivos para este diretório

### 3. Inicie a stack
```bash
docker-compose up -d

# Aguarde 2-3 minutos para tudo inicializar
docker-compose logs -f
```

### 4. Verifique saúde
```bash
bash diagnose.sh --quick
# ou
bash test-scripts.sh health
```

### 5. Acesse os dashboards
- **Grafana**: http://localhost:3000 (admin/admin)
- **Prometheus**: http://localhost:9090
- **Jaeger**: http://localhost:16686
- **Kibana**: http://localhost:5601
- **Node.js App**: http://localhost:3001/health
- **Python App**: http://localhost:8000/health

---

## 📊 O QUE VOCÊ RECEBEU

### Ferramentas de Observabilidade
| Ferramenta | Porta | Função |
|-----------|-------|--------|
| **Prometheus** | 9090 | Coleta e armazena métricas |
| **Grafana** | 3000 | Visualiza métricas em dashboards |
| **Jaeger** | 16686 | Rastreia requisições entre serviços |
| **Elasticsearch** | 9200 | Armazena logs |
| **Kibana** | 5601 | Visualiza e busca logs |
| **Logstash** | 5000 | Pipeline de ingestão de logs |

### Infraestrutura de Suporte
- **PostgreSQL**: Database de exemplo
- **Redis**: Cache de exemplo
- **Node.js + Express**: Aplicação com Prometheus + Jaeger
- **Python + FastAPI**: Aplicação com OpenTelemetry + Logs estruturados

### Recursos de Teste
- Scripts de carga (load testing)
- Teste de latência
- Teste de erros
- Teste de cache
- Teste de memory leak
- Geração de traces distribuídos

---

## 🧪 PRIMEIRO TESTE

```bash
# Teste de carga leve
bash test-scripts.sh load-light

# Vá para Grafana e veja as métricas aumentarem
# http://localhost:3000
```

---

## 📖 DOCUMENTAÇÃO POR USAR

### Para Começar Rápido
→ Leia: **README.md** (15 min)

### Para Entender Tudo
→ Leia: **OBSERVABILITY_TESTING_GUIDE.md** (30 min)
- Componentes explicados
- Métricas que importam
- Testes passo-a-passo
- O que observar em cada ferramenta
- Troubleshooting completo

### Para Referência Rápida
→ Use: **CHEAT_SHEET.md** (5 min)
- Queries PromQL úteis
- Golden Signals
- SLO/SLI
- Debugging com traces

---

## 🎯 ROADMAP SUGERIDO

### Dia 1: Setup & Métricas
1. ✅ Iniciar stack (5 min)
2. ✅ Acessar Grafana (2 min)
3. ✅ Rodar teste de carga (5 min)
4. ✅ Criar dashboard simples em Grafana (10 min)
5. ✅ Entender Prometheus queries (15 min)

### Dia 2: Traces & Logs
1. ✅ Explorar Jaeger UI (10 min)
2. ✅ Rodar teste de erro (5 min)
3. ✅ Procurar erro em Kibana (10 min)
4. ✅ Correlacionar trace_id entre logs e traces (10 min)
5. ✅ Entender distributed tracing (15 min)

### Dia 3: Observabilidade Avançada
1. ✅ Configurar alertas no Prometheus (15 min)
2. ✅ Criar SLO/SLI baseado em dados (20 min)
3. ✅ Testar com memory leak detection (10 min)
4. ✅ Entender Golden Signals (15 min)
5. ✅ Planejar implementação em seu projeto (30 min)

---

## 🔥 QUICK WINS (Implementar no Seu Projeto)

### 1. Adicionar Métricas Básicas (15 min)
```javascript
// Node.js
const client = require('prom-client');
const counter = new client.Counter({ name: 'requests_total' });
app.get('/metrics', async (req, res) => {
  res.end(await client.register.metrics());
});
```

### 2. Estruturar Logs (10 min)
```javascript
logger.info({
  message: 'user_login',
  user_id: userId,
  trace_id: req.traceId,
  duration_ms: 45
});
```

### 3. Habilitar Tracing (20 min)
```javascript
const jaeger = require('jaeger-client');
const tracer = jaeger.initTracer(config);
const span = tracer.startSpan('operation');
// ... seu código
span.finish();
```

---

## ❓ FAQ RÁPIDO

**P: Posso usar em produção?**
R: Essa stack é ótima para desenvolvimento/staging. Para produção, adicione: AlertManager, replicação do Elasticsearch, backup automático.

**P: Como escalar?**
R: Use Kubernetes. Prometheus suporta service discovery automático. Elasticsearch pode usar cluster mode.

**P: Quanto de memória precisa?**
R: Mínimo 4GB. Recomendado 8GB. Com muitos dados, 16GB+.

**P: Como integrar com meu projeto?**
R: 1) Copie o Dockerfile Node.js/Python como template. 2) Adicione dependências. 3) Atualize seu código. 4) Configure Prometheus scraping. 5) Deploy.

**P: Preciso de Elasticsearch?**
R: Para logs, sim. Alternativa leve: use Loki (já incluído em docker-compose).

---

## 🔗 PRÓXIMOS PASSOS

1. **Ler documentação completa**: OBSERVABILITY_TESTING_GUIDE.md
2. **Fazer todos os testes**: bash test-scripts.sh comprehensive
3. **Criar seus dashboards**: No Grafana, com suas métricas
4. **Definir SLOs**: Com base nos dados coletados
5. **Implementar no projeto real**: Seguindo padrões aprendidos

---

## 💬 DÚVIDAS COMUNS

### "Como faço um dashboard que mostre saúde do serviço?"
→ Veja a seção "Grafana (Dashboards)" em OBSERVABILITY_TESTING_GUIDE.md

### "Como encontro a causa de uma latência alta?"
→ Veja "Debugging com Traces" em CHEAT_SHEET.md

### "Qual alerta devo configurar?"
→ Veja "Alerting" em CHEAT_SHEET.md

### "Como monitoro meu banco de dados?"
→ Veja a documentação de PostgreSQL Exporter

---

## ✅ CHECKLIST PRÉ-PRODUÇÃO

- [ ] Aumentar retention do Prometheus
- [ ] Configurar backup de dados (Elasticsearch, Prometheus)
- [ ] Integrar com AlertManager + Slack/PagerDuty
- [ ] Definir e monitorar SLOs
- [ ] Testar failover e recuperação
- [ ] Documentar runbooks para alertas
- [ ] Treinar time em leitura de dashboards
- [ ] Configurar on-call rotation baseado em alerts

---

## 📞 SUPORTE

Se tiver problemas:
1. Rode: `bash diagnose.sh`
2. Verifique logs: `docker-compose logs <service>`
3. Consulte "Troubleshooting" em OBSERVABILITY_TESTING_GUIDE.md

---

**Status**: ✅ Pronto para começar!  
**Última atualização**: Janeiro 2024  
**Criado para**: SRE Engineers, DevOps Professionals, Tech Leads
