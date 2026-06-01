const express = require('express');
const client = require('prom-client');

const app = express();
const port = 3001;

// Ativa a coleta de métricas padrão do sistema para o Prometheus
const collectDefaultMetrics = client.collectDefaultMetrics;
collectDefaultMetrics({ register: client.register });

// Cria uma métrica customizada para contar requisições HTTP
const httpRequestCounter = new client.Counter({
  name: 'http_requests_total',
  help: 'Total number of HTTP requests',
  labelNames: ['method', 'route', 'status_code']
});

// Middleware para registrar métricas de todas as rotas
app.use((req, res, next) => {
  res.on('finish', () => {
    httpRequestCounter.labels(req.method, req.path, res.statusCode).inc();
  });
  next();
});

app.get('/health', (req, res) => {
  res.json({ status: 'UP', service: 'nodejs-app' });
});

app.get('/api/users', (req, res) => {
  res.json([{ id: 1, name: 'User 1' }, { id: 2, name: 'User 2' }]);
});

app.get('/metrics', async (req, res) => {
  res.setHeader('Content-Type', client.register.contentType);
  res.send(await client.register.metrics());
});

app.listen(port, () => {
  console.log(`Node.js app listening at http://localhost:${port}`);
});
