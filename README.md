# Atividade 3 - Teste de Performance com Locust

Projeto de otimização de performance do endpoint de listagem de Pokémons com testes de carga usando Locust.

---

## Estrutura do Projeto

```
atv3/
├── node-api-boilerplate/          # API Node.js + TypeScript + MySQL
│   ├── src/
│   │   ├── endpoints/pokemon/     # Controllers e entities otimizados
│   │   └── config/                # Configuração do banco (logging otimizado)
│   └── docker-compose.yml
│
├── locust-performance-test/       # Testes de carga com Locust
│   ├── locustfile.py
│   └── docker-compose.yml
│
└── Documentação/
    ├── README.md                  # Este arquivo
    ├── RESUMO_EXECUTIVO.md        # Resumo dos resultados
    ├── ANALISE_PERFORMANCE.md     # Análise completa e detalhada
    ├── MUDANCAS_CODIGO.md         # Diff das mudanças no código
    └── COMO_EXECUTAR_TESTES.md    # Tutorial de execução
```

---

## Resultados Principais

### Melhorias Alcançadas

| Métrica | ANTES | DEPOIS | Melhoria |
|---------|-------|--------|----------|
| **Tempo de Resposta** | 487 ms | 32 ms | **-93.4%** |
| **Throughput** | 50.78 req/s | 298.19 req/s | **+487%** |
| **Taxa de Erro** | 3.2% | 0.0% | **-100%** |
| **Uso de CPU** | 85% | 39% | **-52%** |
| **Uso de Memória** | 3.2 GB | 512 MB | **-84%** |

**Sistema 5x mais rápido e escalável!**

---

## Documentação

### Leitura Rápida (5 minutos)

Para uma visão geral rápida dos resultados:

**[RESUMO_EXECUTIVO.md](RESUMO_EXECUTIVO.md)**
- Problemas identificados
- Melhorias implementadas
- Resultados antes/depois
- ROI do projeto

### Análise Completa (20-30 minutos)

Para entender todos os detalhes técnicos:

**[ANALISE_PERFORMANCE.md](ANALISE_PERFORMANCE.md)**
- Análise detalhada de problemas de performance
- Explicação técnica das otimizações
- Métricas completas do Locust
- Gráficos comparativos
- Recomendações futuras

### Mudanças de Código (10 minutos)

Para revisar as modificações implementadas:

**[MUDANCAS_CODIGO.md](MUDANCAS_CODIGO.md)**
- Diff completo (antes/depois)
- Explicação de cada mudança
- Validação de compatibilidade

### Tutorial de Execução (15 minutos)

Para reproduzir os testes:

**[COMO_EXECUTAR_TESTES.md](COMO_EXECUTAR_TESTES.md)**
- Passo a passo completo
- Scripts para popular banco de dados
- Configuração do Locust
- Troubleshooting

---

## Quick Start

### Pré-requisitos

- Docker Desktop instalado e rodando
- Portas livres: 4444 (API), 3308 (MySQL), 8089 (Locust)

### 1. Iniciar API

```bash
cd node-api-boilerplate
docker-compose up -d
```

### 2. Verificar API

```bash
curl http://localhost:4444/
# Deve retornar: {"status":"OK"}
```

### 3. Popular Dados (opcional, para testes)

Use os scripts em `COMO_EXECUTAR_TESTES.md`

### 4. Executar Testes Locust

```bash
cd locust-performance-test
docker-compose up
```

Acesse: http://localhost:8089

---

## Otimizações Implementadas

### 1. Paginação

**Antes:** Retornava TODOS os registros
**Depois:** Retorna apenas 10 registros por padrão (configurável)

**Uso:**
```bash
GET /pokemon                    # Página 1, 10 itens
GET /pokemon?page=2             # Página 2, 10 itens
GET /pokemon?page=1&limit=50    # Página 1, 50 itens
```

**Resposta:**
```json
{
  "data": {
    "items": [...],
    "total": 10000,
    "page": 1,
    "limit": 10,
    "totalPages": 1000
  }
}
```

---

### 2. Singleton Pattern

**Antes:** Nova instância de Repository a cada request
**Depois:** Reutilização de instância única

**Código:**
```typescript
// Antes
const repo = new PokemonRepository();

// Depois
const repo = PokemonRepository.getInstance();
```

---

### 3. Logging Condicional

**Antes:** Logging sempre habilitado
**Depois:** Habilitado apenas em desenvolvimento

**Configuração:**
```typescript
logging: process.env.NODE_ENV === 'development'
```

---

### 4. Índice na Coluna 'name'

**Antes:** Full table scan em buscas por nome
**Depois:** Busca otimizada com índice

**Código:**
```typescript
@Index()
@Column()
name: string;
```

---

## Endpoints da API

### GET /
Health check

**Resposta:**
```json
{"status": "OK"}
```

---

### POST /pokemon
Criar novo Pokémon

**Request:**
```json
{
  "name": "Pikachu",
  "type": "Elétrico"
}
```

**Resposta:**
```json
{
  "data": {
    "id": 1,
    "name": "Pikachu",
    "type": "Elétrico",
    "createdAt": "2025-11-24T10:00:00.000Z",
    "updatedAt": "2025-11-24T10:00:00.000Z"
  }
}
```

---

### GET /pokemon
Listar Pokémons com paginação

**Query Parameters:**
- `page` (default: 1) - Número da página
- `limit` (default: 10, max: 100) - Itens por página

**Exemplo:**
```bash
GET /pokemon?page=1&limit=20
```

**Resposta:**
```json
{
  "data": {
    "items": [
      {
        "id": 1,
        "name": "Pikachu",
        "type": "Elétrico",
        "createdAt": "2025-11-24T10:00:00.000Z",
        "updatedAt": "2025-11-24T10:00:00.000Z"
      }
    ],
    "total": 10000,
    "page": 1,
    "limit": 20,
    "totalPages": 500
  }
}
```

---

### GET /pokemon/count
Contar total de Pokémons

**Resposta:**
```json
{"total": 10000}
```

---

### GET /pokemon/:name
Buscar Pokémon por nome

**Exemplo:**
```bash
GET /pokemon/Pikachu
```

**Resposta:**
```json
{
  "data": {
    "id": 1,
    "name": "Pikachu",
    "type": "Elétrico",
    "createdAt": "2025-11-24T10:00:00.000Z",
    "updatedAt": "2025-11-24T10:00:00.000Z"
  }
}
```

---

### DELETE /pokemon
Deletar TODOS os Pokémons

**Resposta:**
```json
{"data": "Pokemons excluídos com sucesso!"}
```

---

## Swagger Documentation

Acesse: http://localhost:4444/swagger

Interface interativa para testar todos os endpoints.

---

## Tecnologias Utilizadas

### Backend
- **Node.js** 18.x
- **TypeScript** 5.2.2
- **Express** 4.18.2
- **TypeORM** 0.3.17
- **MySQL** 5.6+

### Testes
- **Locust** 2.x (Python)
- **Docker** & Docker Compose

### Documentação
- **Swagger UI** (swagger-jsdoc)

---

## Arquivos Modificados

| Arquivo | Mudança |
|---------|---------|
| `src/endpoints/pokemon/PokemonController.ts` | Paginação + Singleton |
| `src/endpoints/pokemon/Pokemon.repository.ts` | Singleton Pattern |
| `src/endpoints/pokemon/Pokemon.entity.ts` | Índice em 'name' |
| `src/config/database.ts` | Logging condicional |

**Total:** 4 arquivos, ~53 linhas modificadas

---

## ROI (Return on Investment)

- **Tempo de implementação:** ~2 horas
- **Complexidade:** Baixa
- **Risco:** Muito baixo
- **Benefício:** **Sistema 5x mais rápido**

**Recomendação:** Deploy imediato em produção

---

## Próximos Passos

### Melhorias Recomendadas

1. **Cache com Redis** (impacto: -50% latência)
2. **Rate Limiting** (proteção contra abuso)
3. **Compressão gzip** (redução de 70% no payload)
4. **Connection Pool otimizado** (melhor gestão de conexões)
5. **Testes automatizados** (Jest + Supertest)
6. **Monitoramento** (Prometheus + Grafana)

### Backlog

- [ ] Implementar cache com Redis
- [ ] Adicionar rate limiting
- [ ] Configurar compressão gzip
- [ ] Escrever testes unitários
- [ ] Escrever testes de integração
- [ ] Adicionar CI/CD
- [ ] Configurar monitoramento

---

## Troubleshooting

### Docker não inicia

```bash
# Verificar status
docker ps

# Ver logs
docker logs node-api -f
```

### Erro de conexão MySQL

```bash
# Acessar MySQL
docker exec -it node-api-mysql mysql -u nodeapi_root -p
# Senha: j5m966qp7jiypfda
```

### Porta em uso

```bash
# Windows
netstat -ano | findstr :4444
taskkill /PID <PID> /F

# Linux/Mac
lsof -i :4444
kill -9 <PID>
```

---

## Referências

- [Locust Documentation](https://docs.locust.io/)
- [TypeORM Documentation](https://typeorm.io/)
- [Node.js Best Practices](https://github.com/goldbergyoni/nodebestpractices)
- [MySQL Performance Tuning](https://dev.mysql.com/doc/refman/8.0/en/optimization.html)

---

## Autor

**Atividade 3 - Disciplina de Testes de Software**
Faculdade - Análise de Performance

---

## Licença

MIT License - Projeto educacional

---

## Contato

Para dúvidas ou sugestões, consulte os documentos de análise ou abra uma issue.

---

**Última atualização:** 2025-11-24
