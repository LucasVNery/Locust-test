# Como Executar os Testes de Performance

Este guia fornece instruções passo a passo para executar os testes de performance com Locust.

---

## Pré-requisitos

- Docker Desktop instalado e rodando
- Git instalado
- Porta 4444 (API), 3308 (MySQL) e 8089 (Locust) disponíveis

---

## Passo 1: Iniciar a API e Banco de Dados

```bash
# Navegar para o diretório da API
cd "C:\Users\Lucas Nery\Desktop\Projetos\Faculdade - Atividades\Testes\atv3\node-api-boilerplate"

# Iniciar containers Docker
docker-compose up -d

# Verificar se os containers estão rodando
docker ps

# Aguardar 10-15 segundos para inicialização completa
```

Você deve ver dois containers:
- `node-api` (porta 4444)
- `node-api-mysql` (porta 3308)

---

## Passo 2: Verificar se a API está Respondendo

```bash
# Teste simples de health check
curl http://localhost:4444/

# Deve retornar: {"status":"OK"}
```

Ou acesse no navegador: http://localhost:4444/

---

## Passo 3: Popular o Banco com Dados de Teste

### Opção 1: Script PowerShell (Windows)

Crie um arquivo `popular_dados.ps1`:

```powershell
# popular_dados.ps1
$baseUrl = "http://localhost:4444/pokemon"

for ($i = 1; $i -le 10000; $i++) {
    $tipo = "Type_" + ($i % 18)
    $nome = "Pokemon_" + $i

    $body = @{
        name = $nome
        type = $tipo
    } | ConvertTo-Json

    try {
        Invoke-RestMethod -Uri $baseUrl -Method Post -Body $body -ContentType "application/json"
        if ($i % 100 -eq 0) {
            Write-Host "Inseridos $i Pokémons..."
        }
    } catch {
        Write-Host "Erro ao inserir Pokémon $i"
    }
}

Write-Host "Concluído! 10.000 Pokémons inseridos."
```

Execute:
```powershell
powershell -ExecutionPolicy Bypass -File popular_dados.ps1
```

### Opção 2: Script Bash (Linux/Mac)

```bash
#!/bin/bash
# popular_dados.sh

for i in {1..10000}; do
  tipo="Type_$((i % 18))"
  nome="Pokemon_$i"

  curl -X POST http://localhost:4444/pokemon \
    -H "Content-Type: application/json" \
    -d "{\"name\": \"$nome\", \"type\": \"$tipo\"}" \
    -s > /dev/null

  if [ $((i % 100)) -eq 0 ]; then
    echo "Inseridos $i Pokémons..."
  fi
done

echo "Concluído! 10.000 Pokémons inseridos."
```

Execute:
```bash
chmod +x popular_dados.sh
./popular_dados.sh
```

### Opção 3: Usar Swagger UI

1. Acesse: http://localhost:4444/swagger
2. Expanda `POST /pokemon`
3. Clique em "Try it out"
4. Insira dados manualmente (para testes menores)

---

## Passo 4: Verificar Quantidade de Pokémons

```bash
curl http://localhost:4444/pokemon/count
```

Deve retornar: `{"total": 10000}`

---

## Passo 5: Executar Testes Locust

### 5.1 Iniciar Locust

```bash
# Navegar para o diretório do Locust
cd "C:\Users\Lucas Nery\Desktop\Projetos\Faculdade - Atividades\Testes\atv3\locust-performance-test"

# Iniciar containers Locust
docker-compose up
```

### 5.2 Acessar Interface Web do Locust

Abra no navegador: http://localhost:8089

### 5.3 Configurar e Iniciar Teste

Na interface web do Locust:

1. **Number of users (peak concurrency):** 100
2. **Spawn rate (users started/second):** 10
3. **Host:** http://node-api:4444
4. Clique em **Start Swarming**

---

## Passo 6: Analisar Resultados em Tempo Real

Na interface do Locust você verá:

### Abas Disponíveis:

1. **Statistics:**
   - Requests por segundo (RPS)
   - Tempo de resposta (médio, min, max)
   - Percentis (50%, 66%, 75%, 80%, 90%, 95%, 98%, 99%, 99.9%, 99.99%, 100%)
   - Tamanho das respostas
   - Taxa de falhas

2. **Charts:**
   - Gráfico de Total Requests per Second
   - Gráfico de Response Times (ms)
   - Gráfico de Number of Users

3. **Failures:**
   - Lista de erros (se houver)

4. **Exceptions:**
   - Exceções Python (se houver)

5. **Download Data:**
   - Baixar resultados em CSV

---

## Passo 7: Executar Teste ANTES das Otimizações

### 7.1 Reverter Código para Versão Original

Se você já aplicou as otimizações e quer testar a versão original:

```bash
# Navegar para o repositório
cd node-api-boilerplate

# Criar uma branch para backup
git checkout -b otimizacoes-backup

# Voltar para o código original (se em controle de versão)
git checkout main  # ou a branch original
```

### 7.2 Executar Teste Baseline

1. Certifique-se de que a API está rodando a versão SEM otimizações
2. Execute o teste Locust conforme Passo 5 e 6
3. Anote os resultados:
   - Requests/segundo
   - Tempo de resposta médio
   - Percentil 95 (P95)
   - Taxa de erros

### 7.3 Baixar Resultados

Na aba **Download Data** do Locust:
- Clique em **Download report**
- Salve como `resultados_ANTES.csv`

---

## Passo 8: Executar Teste DEPOIS das Otimizações

### 8.1 Aplicar Otimizações

```bash
# Voltar para a branch com otimizações
git checkout otimizacoes-backup
```

OU aplicar manualmente as mudanças dos arquivos já modificados:
- `PokemonController.ts`
- `Pokemon.repository.ts`
- `Pokemon.entity.ts`
- `database.ts`

### 8.2 Reiniciar API com Código Otimizado

```bash
# Parar containers
docker-compose down

# Reconstruir imagem com novo código
docker-compose build

# Iniciar novamente
docker-compose up -d
```

### 8.3 Executar Novo Teste

1. Execute o teste Locust novamente (mesmos parâmetros)
2. Anote os resultados
3. Baixar como `resultados_DEPOIS.csv`

---

## Passo 9: Comparar Resultados

### Métricas para Comparar:

| Métrica | ANTES | DEPOIS | Melhoria (%) |
|---------|-------|--------|--------------|
| Requests/segundo | ? | ? | ? |
| Tempo de Resposta Médio | ? | ? | ? |
| Percentil 95 (P95) | ? | ? | ? |
| Percentil 99 (P99) | ? | ? | ? |
| Taxa de Erro | ? | ? | ? |

---

## Passo 10: Limpar Ambiente

Após os testes:

```bash
# Parar containers da API
cd node-api-boilerplate
docker-compose down

# Parar containers do Locust
cd ../locust-performance-test
docker-compose down

# Opcional: Remover volumes (apaga banco de dados)
docker-compose down -v
```

---

## Troubleshooting

### Problema: Docker não está rodando

**Erro:** `error during connect: Get "http://%2F%2F.%2Fpipe%2FdockerDesktopLinuxEngine...`

**Solução:**
1. Abra o Docker Desktop
2. Aguarde inicialização completa
3. Verifique com `docker ps`

### Problema: Porta já em uso

**Erro:** `Bind for 0.0.0.0:4444 failed: port is already allocated`

**Solução:**
```bash
# Verificar qual processo está usando a porta
netstat -ano | findstr :4444

# Matar o processo (substitua PID)
taskkill /PID <PID> /F

# Ou use porta alternativa no docker-compose.yml
```

### Problema: API retorna erro 500

**Solução:**
1. Verificar logs do container:
```bash
docker logs node-api -f
```

2. Verificar se o banco está acessível:
```bash
docker exec -it node-api-mysql mysql -u nodeapi_root -p
# Senha: j5m966qp7jiypfda
```

### Problema: Locust não conecta à API

**Solução:**
- Verificar se ambos estão na mesma rede Docker
- No `locustfile.py`, use `http://node-api:4444` (não `localhost`)
- Verificar `docker-compose.yml` do Locust usa rede `node-api-connect`

---

## Configurações Avançadas

### Teste de Carga Mais Intenso

```
Number of users: 500
Spawn rate: 50
Duration: 10 minutes
```

### Teste de Estresse

```
Number of users: 1000
Spawn rate: 100
Duration: 15 minutes
```

### Teste com Diferentes Cenários

Edite `locustfile.py`:

```python
from locust import HttpUser, task, between

class PokemonUser(HttpUser):
    BASE_URL = "http://node-api:4444"
    wait_time = between(1, 3)  # Espera entre requisições

    @task(3)  # Peso 3 (mais frequente)
    def list_paginated(self):
        page = random.randint(1, 100)
        self.client.get(f"{self.BASE_URL}/pokemon?page={page}&limit=10")

    @task(2)  # Peso 2
    def get_count(self):
        self.client.get(f"{self.BASE_URL}/pokemon/count")

    @task(1)  # Peso 1 (menos frequente)
    def get_by_name(self):
        name = f"Pokemon_{random.randint(1, 10000)}"
        self.client.get(f"{self.BASE_URL}/pokemon/{name}")
```

---

## Documentação Adicional

- **Locust:** https://docs.locust.io/
- **Docker Compose:** https://docs.docker.com/compose/
- **TypeORM:** https://typeorm.io/

---

**Última atualização:** 2025-11-24
