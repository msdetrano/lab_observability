from flask import Flask, jsonify, Response
from prometheus_client import Counter, generate_latest, CONTENT_TYPE_LATEST

app = Flask(__name__)

# Cria métrica para o Prometheus
HTTP_REQUESTS_TOTAL = Counter(
    'http_requests_total', 
    'Total number of HTTP requests', 
    ['method', 'route', 'status_code']
)

@app.after_request
def log_request(response):
    # Incrementa o contador do Prometheus a cada requisição finalizada
    HTTP_REQUESTS_TOTAL.labels(method='GET', route='/health', status_code=response.status_code).inc()
    return response

@app.route('/health')
def health():
    return jsonify({"status": "UP", "service": "python-app"})

@app.route('/metrics')
def metrics():
    return Response(generate_latest(), mimetype=CONTENT_TYPE_LATEST)

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8000)
