FROM python:3.10-slim
WORKDIR /app
COPY requirements.txt .

# Linha alterada para ignorar a validação estrita de SSL apenas nesses domínios confiáveis
RUN pip install --no-cache-dir \
    --trusted-host pypi.org \
    --trusted-host pypi.python.org \
    --trusted-host files.pythonhosted.org \
    -r requirements.txt

COPY . .
EXPOSE 8000
CMD ["python", "src/main.py"]
