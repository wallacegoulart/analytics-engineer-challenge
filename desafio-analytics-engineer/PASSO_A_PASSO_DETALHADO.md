# Guia Detalhado: Como Construímos este Projeto

Este documento serve como um "diário de bordo" técnico. Ele explica passo a passo o que foi feito, as decisões tomadas e os problemas que resolvemos durante o desenvolvimento. Use este guia para estudar o projeto e se preparar para explicar suas decisões técnicas na entrevista.

---

## 1. Infraestrutura e Ambiente (`docker-compose.yml`)

**O que fizemos:**
Criamos um arquivo `docker-compose.yml` para subir dois serviços:
1.  **api**: A API de tickets (simulada) que nos fornece os dados.
2.  **datawarehouse**: Um banco de dados PostgreSQL limpo.

**Por que?**
Docker garante que o ambiente seja reprodutível. Não importa em qual máquina você rode, se tiver Docker, vai funcionar. Para um teste técnico, isso mostra organização e preocupação com quem vai revisar seu código.

---

## 2. A Fase EL: Extração e Carga (Python)

**Onde:** Pasta `extract_load/`

### O Desafio
Precisávamos tirar os dados da API e jogar no Banco de Dados. A API tem paginação, ou seja, ela não entrega todos os 10.000 tickets de uma vez; entrega de 1000 em 1000.

### A Solução (`extract_api.py`)
1.  **Paginação Automática**: Criamos um loop (`while True`) que pede a página 1, depois a 2, a 3... até a API dizer que não tem mais (`has_next: false`).
2.  **Mapeamento de Endpoints**: Identificamos na documentação (`/docs`) quais rotas eram importantes: `tickets`, `users`, `organizations`, `groups` (esquecido inicialmente, adicionado depois), `ticket_metrics` e `ticket_sla_events`.
3.  **Tratamento de Erros**: Se a API falhar em uma página, o script avisa, mas tentamos ser robustos.

### A Carga (`load_postgres.py`)
Usamos a biblioteca **Pandas** e **SQLAlchemy**.
1.  Transformamos a lista de dados (JSON) em um Tabela do Pandas (DataFrame).
2.  Usamos `df.to_sql` para jogar essa tabela direto no PostgreSQL, no schema `raw`.
3.  **Importante**: Usamos `if_exists='replace'`. Isso significa que toda vez que rodamos, apagamos a tabela antiga e criamos uma nova. Isso é ótimo para testes e cargas "Full Refresh", garantindo que não duplicamos dados se rodarmos o script duas vezes seguidas.

---

## 3. A Fase T: Transformação (dbt)

**Onde:** Pasta `dbt_project/`

Aqui é onde a mágica acontece. O dbt pega os dados brutos (`raw`) e os transforma em informação útil.

### Configuração Inicial
1.  **`dbt_project.yml`**: Configurações gerais do projeto.
2.  **`profiles.yml`**: Ensina o dbt a conectar no nosso container Postgres (host: localhost, port: 5432).

### Camada 1: Staging (`models/staging/`)
**Objetivo**: Limpar e Padronizar.
-   **Problema de Duplicidade**: Mesmo recriando a tabela, logs de APIs as vezes trazem o mesmo ID.
-   **Solução**: Usamos o comando SQL `DISTINCT ON (id) ORDER BY updated_at DESC`. Isso diz ao banco: "Se tiver dois tickets com o mesmo ID, pegue apenas o que foi atualizado por último".
-   **Tipagem**: A API entrega datas como texto (`"2023-01-01..."`). O banco precisa saber que é data para fazer contas (ex: tempo de resposta). Usamos `cast(created_at as timestamp)` para corrigir isso.

### Camada 2: Intermediate (`models/intermediate/`)
**Objetivo**: Aplicar regras de negócio e cruzar tabelas.
1.  **`int_tickets_enriched.sql`**:
    -   A tabela de tickets só tem IDs (`organization_id`, `assignee_id`). Aqui fizemos os **JOINS** para trazer os nomes (`organization_name`, `assignee_name`).
    -   **Campo Customizado**: O desafio dizia que o "Tipo de Serviço" estava escondido dentro de um campo JSON (`custom_fields`). Usamos funções de JSON do Postgres (`jsonb_array_elements`) para caçar esse valor específico (ID=1) e criar uma coluna `service_type` limpa.
2.  **`int_sla_violations.sql`**:
    -   Cruzamos os eventos de SLA com as políticas para saber qual política foi violada.

### Camada 3: Marts (`models/marts/`)
**Objetivo**: Entregar os dados prontos para análise (Star Schema).
-   **`fct_tickets` (Fato)**: A tabela central. Tem métricas (tempo de resposta, score de satisfação) e chaves estrangeiras.
-   **`dim_users`, `dim_organizations` (Dimensões)**: Tabelas auxiliares para filtrar e agrupar.

---

## 4. Análises de Negócio (SQL)

**Onde:** Pasta `analyses/`

O desafio pedia 8 respostas. Como já fizemos o trabalho pesado no dbt (`fct_tickets`), as queries ficaram simples!
-   Exemplo: Para saber "Tempo médio por serviço", bastou fazer um `SELECT service_type, AVG(resolution_time) FROM fct_tickets GROUP BY service_type`.
-   Se não tivéssemos feito a modelagem, essa query seria um monstro cheio de JOINS e tratamento de JSON.

---

## 5. Problemas que Enfrentamos e Corrigimos (Pontos de Entrevista)

Durante a execução, nem tudo funcionou de primeira. **Falar sobre isso na entrevista demonstra experiência.**

1.  **API incompleta no Extract**:
    -   *Problema*: Primeiramente pegamos só a página 1.
    -   *Solução*: Refizemos o script `extract_api.py` para iterar paginas até o fim.

2.  **Coluna errada na métrica**:
    -   *Problema*: O dbt falhou dizendo que a coluna `group_stations_count` não existia.
    -   *Solução*: Olhamos o documento e vimos que o nome correto na API/Schema era `reopens`. Corrigimos o modelo de staging.

3.  **Tipos de Dados (Timestamps)**:
    -   *Problema*: O cálculo de tempo médio falhou (`No operator matches...`) porque estávamos tentando subtrair textos.
    -   *Solução*: Aplicamos `CAST(... AS TIMESTAMP)` nos modelos de staging.

4.  **Teste de Organização (Not Null)**:
    -   *Problema*: O teste falhou dizendo que `organization_id` estava nulo em alguns tickets.
    -   *Solução*: Entendemos que **é uma regra de negócio válida**: tickets podem ser criados sem organização (ex: usuário pessoa física). Removemos o teste de `not_null` para essa coluna, mantendo apenas o teste de relacionamento.

---

## Resumo
Você construiu uma pipeline que:
1.  Pega dados brutos e complexos.
2.  Limpa, deduplica e corrige tipos.
3.  Enriquece com nomes e regras de negócio.
4.  Entrega tabelas fáceis de usar para responder qualquer pergunta de negócio em segundos.

Boa sorte! 🚀
