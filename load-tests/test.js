import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  vus: 10,           // Quantidade de usuários virtuais simultâneos
  duration: '30s',   // Duração total do teste
};

export default function () {
  // Fazendo uma requisição para a rota de healthcheck da sua aplicação NodeJS
  // Como o K6 está na mesma rede do Docker, usamos o nome do container "nodejs-app"
  const res = http.get('http://nodejs-app:3001/health');
  
  // Verifica se a resposta foi sucesso (status 200)
  check(res, {
    'status is 200': (r) => r.status === 200,
  });

  // Pausa de 1 segundo entre as requisições de cada usuário para simular um humano
  sleep(1);
}