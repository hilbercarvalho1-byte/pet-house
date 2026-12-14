# Contexto do Projeto — Sistema de Gerenciamento de Banho e Tosa

> **Status:** Estrutura inicial de banco de dados em andamento (Docker Compose do MySQL criado; schema de tabelas e código da aplicação ainda não implementados).

## 1. Visão Geral

Sistema web para gerenciamento completo de um estabelecimento de **Banho e Tosa**, cobrindo cadastros operacionais, gestão de clientes e múltiplos pets, agendamentos, histórico de atendimentos e visualização da agenda mensal.

---

## 2. Stack Tecnológica e Infraestrutura

- **Backend:** Node.js
- **Frontend:** React.js
- **Banco de Dados:** MySQL
- **Conteinerização:** Docker (toda a aplicação — frontend, backend e banco de dados — deve rodar em containers)

---

## 3. Requisitos Funcionais

### 3.1. Cadastros Básicos
- **Funcionários:** Cadastro e gerenciamento dos colaboradores/profissionais do banho e tosa.
- **Produtos:** Cadastro e gerenciamento dos produtos utilizados ou comercializados.
- **Serviços:** Cadastro e gerenciamento dos serviços oferecidos (ex.: banho, tosa, pacotes, etc.).

### 3.2. Clientes e Pets
- **Cadastro de Clientes:** Armazenamento dos dados cadastrais do cliente (tutor).
- **Cadastro de Pets:**
  - Deve permitir identificar se o pet é **gato** ou **cachorro**.
  - Deve permitir o cadastro de **mais de um pet por cliente** (relacionamento de um cliente para múltiplos pets).

### 3.3. Agendamentos e Agenda Mensal
- **Agendamento de Atendimento:** Capacidade de agendar atendimentos vinculando cliente, pet(s), serviço(s), data/horário e demais informações necessárias.
- **Histórico do Cliente:** Todos os agendamentos/atendimentos realizados devem ficar salvos e acessíveis no histórico de cada cliente.
- **Visão do Mês Corrente:**
  - Visualização de **todos os atendimentos** do mês corrente.
  - Visualização dos **horários vagos** (disponíveis para agendamento) no mês corrente.

---

## 4. Requisitos Não Funcionais e Banco de Dados

- **Extensibilidade do Banco de Dados:** A estrutura do banco MySQL deve ser planejada de forma modular e extensível (ex.: utilizando controle de versão de schema / *migrations*), permitindo adicionar novos campos e melhorias futuras sem comprometer os dados existentes.
- **Ambiente Conteinerizado:** Configuração via Docker para facilitar o isolamento, execução e portabilidade de todos os serviços (frontend, backend e banco de dados).

---

## 5. Registro do que já foi criado

### 5.1. Banco de Dados MySQL via Docker Compose
Configuração inicial criada para provisionamento isolado do banco de dados:

- **`docker-compose.yml`:**
  - Serviço `mysql` usando a imagem `mysql:8.4` (`container_name: pet-house-mysql`, `restart: unless-stopped`).
  - Configuração de charset/collation `utf8mb4` / `utf8mb4_unicode_ci` e timezone padrão `America/Sao_Paulo`.
  - Porta exposta via `${MYSQL_PORT:-3306}:3306`.
  - Variáveis de ambiente com fallback padrão (`MYSQL_DATABASE=pet_house`, `MYSQL_USER=pet_house`, `MYSQL_PASSWORD`, `MYSQL_ROOT_PASSWORD`, `TZ`).
  - Persistência de dados no volume nomeado `mysql_data` (`/var/lib/mysql`).
  - Rede bridge dedicada `pet-house-network` para futura integração com backend e frontend.
  - `healthcheck` configurado com `mysqladmin ping` (intervalo de `10s`, timeout `5s`, `5` retentativas, `start_period` de `30s`).
- **`.env.example`:** modelo das variáveis de ambiente utilizadas pelo `docker-compose.yml`.
- **`.gitignore`:** configurado para ignorar o arquivo `.env`.
- **Validação:** sintaxe e resolução das variáveis verificadas via `docker compose config` (sem subir containers ainda).
