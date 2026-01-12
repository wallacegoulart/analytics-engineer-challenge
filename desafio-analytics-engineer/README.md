# Analytics Engineering Challenge 

Solução para o teste técnico de Analytics Engineer, implementando ingestão, armazenamento e transformação de dados com **Python**, **PostgreSQL** e **dbt**.

## Arquitetura
Pipeline ELT funcional rodando em containers Docker:
1. **Ingestão (Python)**: Scripts customizados para consumo de API paginada e tratamento de JSONs complexos.
2. **Armazenamento (PostgreSQL)**: Data Warehouse local.
3. **Transformação (dbt)**: Modelagem dimensional (Star Schema) e testes de qualidade de dados.

## Como Executar
Todos os serviços sobem via Docker para garantir reprodutibilidade.

### 1. Iniciar Infraestrutura
```bash
docker compose up -d
```
*Aguarde a API e o Postgres iniciarem.*

### 2. Preparar Ambiente
```bash
pip install -r requirements.txt
```

### 3. Rodar Pipeline
```bash
# Extração e Carga (Python)
python -m extract_load.load_postgres

# Transformação e Testes (dbt)
# Opção via runner (se não tiver dbt CLI instalado)
python dbt_runner.py build --project-dir dbt_project --profiles-dir dbt_project
```

## Estrutura do Projeto
- `extract_load/`: Scripts de ingestão (Python).
- `dbt_project/`: Modelos SQL, testes e documentação.
    - `models/staging`: Limpeza e deduplicação.
    - `models/intermediate`: Regras de negócio e joins.
    - `models/marts`: Tabelas finais para análise (Fato/Dimensão).
- `analyses/`: Queries SQL respondendo às perguntas do case.

---
**Autor**: Candidato
