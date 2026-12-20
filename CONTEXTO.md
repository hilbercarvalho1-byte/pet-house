# Contexto do Projeto — Sistema de Gerenciamento de Banho e Tosa

> **Status:** Infraestrutura Docker do MySQL configurada (e container já inicializado em ambiente local), modelagem relacional documentada e script inicial `001_create_initial_tables.sql` criado (aguardando execução das tabelas no container e sequência com backend/frontend).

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

### 5.2. Scripts SQL Versionados (Migrations)
Estrutura de versionamento de schema criada para permitir evolução incremental do banco de dados:

- **`database/migrations/001_create_initial_tables.sql`:** script SQL inicial contendo os comandos `CREATE TABLE IF NOT EXISTS` das 10 tabelas da modelagem (`clientes`, `pets`, `funcionarios`, `servicos`, `produtos`, `agendamentos`, `agendamento_itens`, `agendamento_produtos`, `horarios_funcionamento` e `bloqueios_agenda`).
- **Comportamento na inicialização do Docker (`docker compose up -d`):**
  - Atualmente o `docker-compose.yml` monta apenas `mysql_data:/var/lib/mysql`, **sem** mapear `database/migrations/` para `/docker-entrypoint-initdb.d`. Portanto, subir o container com `docker compose up -d` **não cria as tabelas automaticamente**.
  - Além disso, o mecanismo `/docker-entrypoint-initdb.d` da imagem oficial do MySQL só executa scripts na **primeira inicialização** de um volume vazio. Como o container já foi subido anteriormente, o volume `mysql_data` já existe.
  - Por isso, no ambiente atual, o script deve ser executado manualmente via redirecionamento de arquivo (`docker exec -i ... < database/migrations/001_create_initial_tables.sql`).
- **Convenção para futuras alterações:** novas mudanças estruturais (ex.: adição de colunas, índices ou novas tabelas) devem ser criadas em novos arquivos numerados sequencialmente (`002_...sql`, `003_...sql`) dentro de `database/migrations/`, preservando o histórico sem editar scripts já aplicados.

---

## 6. Modelagem Sugerida do Banco de Dados (MySQL)

Estrutura relacional planejada para atender integralmente aos requisitos do sistema, mantendo integridade histórica e facilidade de evolução via *migrations* futuras.

### Visão Geral dos Relacionamentos
- **`clientes` 1:N `pets`:** um tutor pode possuir múltiplos pets (cachorro ou gato).
- **`clientes` 1:N `agendamentos`:** todo agendamento fica vinculado ao cliente, garantindo o histórico completo de atendimentos.
- **`agendamentos` 1:N `agendamento_itens`:** permite vincular **múltiplos pets e múltiplos serviços** em um mesmo agendamento, além de registrar o **funcionário** responsável, a duração e o preço praticado na data.
- **`agendamentos` 1:N `agendamento_produtos`:** registra produtos utilizados no atendimento (consumo interno) ou comercializados ao cliente.
- **`horarios_funcionamento` e `bloqueios_agenda`:** fornecem a base de disponibilidade para o cálculo dos **horários vagos do mês corrente**.

### Detalhamento das Tabelas e Colunas

#### 1. `clientes`
Cadastro dos tutores.
- `id` (`BIGINT UNSIGNED`, PK, AI)
- `nome` (`VARCHAR(150)`, NOT NULL)
- `cpf` (`VARCHAR(14)`, NULL, UNIQUE)
- `telefone` (`VARCHAR(20)`, NOT NULL)
- `whatsapp` (`VARCHAR(20)`, NULL)
- `email` (`VARCHAR(150)`, NULL)
- `endereco` (`VARCHAR(255)`, NULL)
- `observacoes` (`TEXT`, NULL)
- `ativo` (`TINYINT(1)`, NOT NULL, DEFAULT `1`)
- `created_at` / `updated_at` (`TIMESTAMP`)

#### 2. `pets`
Cadastro dos pets vinculados aos clientes.
- `id` (`BIGINT UNSIGNED`, PK, AI)
- `cliente_id` (`BIGINT UNSIGNED`, NOT NULL, FK -> `clientes.id`)
- `nome` (`VARCHAR(100)`, NOT NULL)
- `especie` (`ENUM('CACHORRO', 'GATO')`, NOT NULL)
- `raca` (`VARCHAR(100)`, NULL)
- `porte` (`ENUM('PEQUENO', 'MEDIO', 'GRANDE', 'GIGANTE')`, NULL)
- `sexo` (`ENUM('MACHO', 'FEMEA', 'NAO_INFORMADO')`, NOT NULL, DEFAULT `'NAO_INFORMADO'`)
- `data_nascimento` (`DATE`, NULL)
- `peso_kg` (`DECIMAL(5,2)`, NULL)
- `pelagem` (`VARCHAR(80)`, NULL)
- `alergias_cuidados` (`TEXT`, NULL)
- `ativo` (`TINYINT(1)`, NOT NULL, DEFAULT `1`)
- `created_at` / `updated_at` (`TIMESTAMP`)

#### 3. `funcionarios`
Cadastro de colaboradores/profissionais do banho e tosa.
- `id` (`BIGINT UNSIGNED`, PK, AI)
- `nome` (`VARCHAR(150)`, NOT NULL)
- `cpf` (`VARCHAR(14)`, NULL, UNIQUE)
- `telefone` (`VARCHAR(20)`, NULL)
- `email` (`VARCHAR(150)`, NULL)
- `cargo` (`VARCHAR(80)`, NOT NULL)
- `especialidade` (`VARCHAR(120)`, NULL)
- `comissao_percentual` (`DECIMAL(5,2)`, NOT NULL, DEFAULT `0.00`)
- `data_admissao` (`DATE`, NULL)
- `ativo` (`TINYINT(1)`, NOT NULL, DEFAULT `1`)
- `created_at` / `updated_at` (`TIMESTAMP`)

#### 4. `servicos`
Cadastro dos serviços oferecidos (banho, tosa, pacotes, etc.).
- `id` (`BIGINT UNSIGNED`, PK, AI)
- `nome` (`VARCHAR(120)`, NOT NULL)
- `descricao` (`TEXT`, NULL)
- `categoria` (`ENUM('BANHO', 'TOSA', 'PACOTE', 'OUTROS')`, NOT NULL, DEFAULT `'OUTROS'`)
- `especie_alvo` (`ENUM('CACHORRO', 'GATO', 'AMBOS')`, NOT NULL, DEFAULT `'AMBOS'`)
- `porte_alvo` (`ENUM('PEQUENO', 'MEDIO', 'GRANDE', 'GIGANTE', 'TODOS')`, NOT NULL, DEFAULT `'TODOS'`)
- `duracao_minutos` (`INT UNSIGNED`, NOT NULL) — base para cálculo de duração e horários vagos
- `preco` (`DECIMAL(10,2)`, NOT NULL)
- `ativo` (`TINYINT(1)`, NOT NULL, DEFAULT `1`)
- `created_at` / `updated_at` (`TIMESTAMP`)

#### 5. `produtos`
Cadastro de produtos utilizados nos atendimentos ou vendidos aos clientes.
- `id` (`BIGINT UNSIGNED`, PK, AI)
- `nome` (`VARCHAR(150)`, NOT NULL)
- `codigo_barras` (`VARCHAR(60)`, NULL, UNIQUE)
- `descricao` (`TEXT`, NULL)
- `categoria` (`VARCHAR(80)`, NULL)
- `finalidade` (`ENUM('USO_INTERNO', 'VENDA', 'AMBOS')`, NOT NULL, DEFAULT `'AMBOS'`)
- `unidade_medida` (`VARCHAR(20)`, NOT NULL, DEFAULT `'UN'`)
- `preco_custo` (`DECIMAL(10,2)`, NULL)
- `preco_venda` (`DECIMAL(10,2)`, NULL)
- `estoque_atual` (`DECIMAL(10,2)`, NOT NULL, DEFAULT `0.00`)
- `estoque_minimo` (`DECIMAL(10,2)`, NOT NULL, DEFAULT `0.00`)
- `ativo` (`TINYINT(1)`, NOT NULL, DEFAULT `1`)
- `created_at` / `updated_at` (`TIMESTAMP`)

#### 6. `agendamentos`
Cabeçalho do agendamento/atendimento (alimenta o histórico do cliente e a agenda mensal).
- `id` (`BIGINT UNSIGNED`, PK, AI)
- `cliente_id` (`BIGINT UNSIGNED`, NOT NULL, FK -> `clientes.id`)
- `data_hora_inicio` (`DATETIME`, NOT NULL)
- `data_hora_fim` (`DATETIME`, NOT NULL)
- `status` (`ENUM('AGENDADO', 'CONFIRMADO', 'EM_ATENDIMENTO', 'CONCLUIDO', 'CANCELADO', 'NAO_COMPARECEU')`, NOT NULL, DEFAULT `'AGENDADO'`)
- `valor_total` (`DECIMAL(10,2)`, NOT NULL, DEFAULT `0.00`)
- `observacoes` (`TEXT`, NULL)
- `motivo_cancelamento` (`VARCHAR(255)`, NULL)
- `created_at` / `updated_at` (`TIMESTAMP`)

#### 7. `agendamento_itens`
Itens do agendamento: vincula cada pet e serviço (e opcionalmente o funcionário) ao agendamento, preservando preço e duração da época.
- `id` (`BIGINT UNSIGNED`, PK, AI)
- `agendamento_id` (`BIGINT UNSIGNED`, NOT NULL, FK -> `agendamentos.id`)
- `pet_id` (`BIGINT UNSIGNED`, NOT NULL, FK -> `pets.id`)
- `servico_id` (`BIGINT UNSIGNED`, NOT NULL, FK -> `servicos.id`)
- `funcionario_id` (`BIGINT UNSIGNED`, NULL, FK -> `funcionarios.id`)
- `duracao_minutos` (`INT UNSIGNED`, NOT NULL)
- `preco_unitario` (`DECIMAL(10,2)`, NOT NULL)
- `observacoes` (`VARCHAR(255)`, NULL)
- `created_at` / `updated_at` (`TIMESTAMP`)

#### 8. `agendamento_produtos`
Produtos consumidos durante o atendimento ou comercializados junto ao agendamento.
- `id` (`BIGINT UNSIGNED`, PK, AI)
- `agendamento_id` (`BIGINT UNSIGNED`, NOT NULL, FK -> `agendamentos.id`)
- `produto_id` (`BIGINT UNSIGNED`, NOT NULL, FK -> `produtos.id`)
- `tipo_uso` (`ENUM('CONSUMO_INTERNO', 'VENDA')`, NOT NULL, DEFAULT `'CONSUMO_INTERNO'`)
- `quantidade` (`DECIMAL(10,2)`, NOT NULL, DEFAULT `1.00`)
- `preco_unitario` (`DECIMAL(10,2)`, NOT NULL, DEFAULT `0.00`)
- `observacoes` (`VARCHAR(255)`, NULL)
- `created_at` (`TIMESTAMP`)

#### 9. `horarios_funcionamento`
Grade semanal de funcionamento do estabelecimento para cálculo automático dos horários vagos do mês.
- `id` (`BIGINT UNSIGNED`, PK, AI)
- `dia_semana` (`TINYINT UNSIGNED`, NOT NULL, UNIQUE) — `0` (domingo) a `6` (sábado)
- `aberto` (`TINYINT(1)`, NOT NULL, DEFAULT `1`)
- `hora_abertura` (`TIME`, NULL)
- `hora_fechamento` (`TIME`, NULL)
- `intervalo_inicio` (`TIME`, NULL)
- `intervalo_fim` (`TIME`, NULL)
- `slot_minutos` (`INT UNSIGNED`, NOT NULL, DEFAULT `30`)
- `capacidade_simultanea` (`INT UNSIGNED`, NOT NULL, DEFAULT `1`)
- `created_at` / `updated_at` (`TIMESTAMP`)

#### 10. `bloqueios_agenda`
Bloqueios pontuais (feriados, folgas de funcionários ou indisponibilidades) considerados no cálculo de horários vagos.
- `id` (`BIGINT UNSIGNED`, PK, AI)
- `funcionario_id` (`BIGINT UNSIGNED`, NULL, FK -> `funcionarios.id`) — `NULL` indica bloqueio geral do estabelecimento
- `data_hora_inicio` (`DATETIME`, NOT NULL)
- `data_hora_fim` (`DATETIME`, NOT NULL)
- `motivo` (`VARCHAR(150)`, NOT NULL)
- `created_at` / `updated_at` (`TIMESTAMP`)

> **Nota sobre extensibilidade (Migrations):** Ao estruturar o backend em Node.js, recomenda-se gerenciar alterações futuras deste schema por meio de uma ferramenta de *migrations* (ex.: Knex, Prisma ou Sequelize), que criará automaticamente sua própria tabela de versionamento no banco.

---

## 7. Comandos SQL para Criação das Tabelas

Comandos prontos para execução no MySQL 8.4 (`pet_house`):

```sql
USE pet_house;

CREATE TABLE IF NOT EXISTS clientes (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(150) NOT NULL,
  cpf VARCHAR(14) NULL,
  telefone VARCHAR(20) NOT NULL,
  whatsapp VARCHAR(20) NULL,
  email VARCHAR(150) NULL,
  endereco VARCHAR(255) NULL,
  observacoes TEXT NULL,
  ativo TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_clientes_cpf (cpf),
  INDEX idx_clientes_nome (nome),
  INDEX idx_clientes_telefone (telefone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS pets (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  cliente_id BIGINT UNSIGNED NOT NULL,
  nome VARCHAR(100) NOT NULL,
  especie ENUM('CACHORRO', 'GATO') NOT NULL,
  raca VARCHAR(100) NULL,
  porte ENUM('PEQUENO', 'MEDIO', 'GRANDE', 'GIGANTE') NULL,
  sexo ENUM('MACHO', 'FEMEA', 'NAO_INFORMADO') NOT NULL DEFAULT 'NAO_INFORMADO',
  data_nascimento DATE NULL,
  peso_kg DECIMAL(5,2) NULL,
  pelagem VARCHAR(80) NULL,
  alergias_cuidados TEXT NULL,
  ativo TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_pets_cliente_id (cliente_id),
  INDEX idx_pets_especie (especie),
  CONSTRAINT fk_pets_cliente
    FOREIGN KEY (cliente_id) REFERENCES clientes (id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS funcionarios (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(150) NOT NULL,
  cpf VARCHAR(14) NULL,
  telefone VARCHAR(20) NULL,
  email VARCHAR(150) NULL,
  cargo VARCHAR(80) NOT NULL,
  especialidade VARCHAR(120) NULL,
  comissao_percentual DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  data_admissao DATE NULL,
  ativo TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_funcionarios_cpf (cpf),
  INDEX idx_funcionarios_ativo (ativo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS servicos (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(120) NOT NULL,
  descricao TEXT NULL,
  categoria ENUM('BANHO', 'TOSA', 'PACOTE', 'OUTROS') NOT NULL DEFAULT 'OUTROS',
  especie_alvo ENUM('CACHORRO', 'GATO', 'AMBOS') NOT NULL DEFAULT 'AMBOS',
  porte_alvo ENUM('PEQUENO', 'MEDIO', 'GRANDE', 'GIGANTE', 'TODOS') NOT NULL DEFAULT 'TODOS',
  duracao_minutos INT UNSIGNED NOT NULL,
  preco DECIMAL(10,2) NOT NULL,
  ativo TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_servicos_ativo_categoria (ativo, categoria),
  CONSTRAINT chk_servicos_duracao CHECK (duracao_minutos > 0),
  CONSTRAINT chk_servicos_preco CHECK (preco >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS produtos (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(150) NOT NULL,
  codigo_barras VARCHAR(60) NULL,
  descricao TEXT NULL,
  categoria VARCHAR(80) NULL,
  finalidade ENUM('USO_INTERNO', 'VENDA', 'AMBOS') NOT NULL DEFAULT 'AMBOS',
  unidade_medida VARCHAR(20) NOT NULL DEFAULT 'UN',
  preco_custo DECIMAL(10,2) NULL,
  preco_venda DECIMAL(10,2) NULL,
  estoque_atual DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  estoque_minimo DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  ativo TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_produtos_codigo_barras (codigo_barras),
  INDEX idx_produtos_ativo_finalidade (ativo, finalidade)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS agendamentos (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  cliente_id BIGINT UNSIGNED NOT NULL,
  data_hora_inicio DATETIME NOT NULL,
  data_hora_fim DATETIME NOT NULL,
  status ENUM('AGENDADO', 'CONFIRMADO', 'EM_ATENDIMENTO', 'CONCLUIDO', 'CANCELADO', 'NAO_COMPARECEU') NOT NULL DEFAULT 'AGENDADO',
  valor_total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  observacoes TEXT NULL,
  motivo_cancelamento VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_agendamentos_cliente_data (cliente_id, data_hora_inicio),
  INDEX idx_agendamentos_periodo (data_hora_inicio, data_hora_fim),
  INDEX idx_agendamentos_status_data (status, data_hora_inicio),
  CONSTRAINT fk_agendamentos_cliente
    FOREIGN KEY (cliente_id) REFERENCES clientes (id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_agendamentos_intervalo CHECK (data_hora_fim > data_hora_inicio),
  CONSTRAINT chk_agendamentos_valor CHECK (valor_total >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS agendamento_itens (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  agendamento_id BIGINT UNSIGNED NOT NULL,
  pet_id BIGINT UNSIGNED NOT NULL,
  servico_id BIGINT UNSIGNED NOT NULL,
  funcionario_id BIGINT UNSIGNED NULL,
  duracao_minutos INT UNSIGNED NOT NULL,
  preco_unitario DECIMAL(10,2) NOT NULL,
  observacoes VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_agendamento_itens_agendamento (agendamento_id),
  INDEX idx_agendamento_itens_pet (pet_id),
  INDEX idx_agendamento_itens_funcionario (funcionario_id),
  CONSTRAINT fk_agendamento_itens_agendamento
    FOREIGN KEY (agendamento_id) REFERENCES agendamentos (id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_agendamento_itens_pet
    FOREIGN KEY (pet_id) REFERENCES pets (id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_agendamento_itens_servico
    FOREIGN KEY (servico_id) REFERENCES servicos (id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_agendamento_itens_funcionario
    FOREIGN KEY (funcionario_id) REFERENCES funcionarios (id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_agendamento_itens_duracao CHECK (duracao_minutos > 0),
  CONSTRAINT chk_agendamento_itens_preco CHECK (preco_unitario >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS agendamento_produtos (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  agendamento_id BIGINT UNSIGNED NOT NULL,
  produto_id BIGINT UNSIGNED NOT NULL,
  tipo_uso ENUM('CONSUMO_INTERNO', 'VENDA') NOT NULL DEFAULT 'CONSUMO_INTERNO',
  quantidade DECIMAL(10,2) NOT NULL DEFAULT 1.00,
  preco_unitario DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  observacoes VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_agendamento_produtos_agendamento (agendamento_id),
  INDEX idx_agendamento_produtos_produto (produto_id),
  CONSTRAINT fk_agendamento_produtos_agendamento
    FOREIGN KEY (agendamento_id) REFERENCES agendamentos (id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_agendamento_produtos_produto
    FOREIGN KEY (produto_id) REFERENCES produtos (id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_agendamento_produtos_qtd CHECK (quantidade > 0),
  CONSTRAINT chk_agendamento_produtos_preco CHECK (preco_unitario >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS horarios_funcionamento (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  dia_semana TINYINT UNSIGNED NOT NULL,
  aberto TINYINT(1) NOT NULL DEFAULT 1,
  hora_abertura TIME NULL,
  hora_fechamento TIME NULL,
  intervalo_inicio TIME NULL,
  intervalo_fim TIME NULL,
  slot_minutos INT UNSIGNED NOT NULL DEFAULT 30,
  capacidade_simultanea INT UNSIGNED NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_horarios_dia_semana (dia_semana),
  CONSTRAINT chk_horarios_dia_semana CHECK (dia_semana BETWEEN 0 AND 6),
  CONSTRAINT chk_horarios_slot CHECK (slot_minutos > 0),
  CONSTRAINT chk_horarios_capacidade CHECK (capacidade_simultanea > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS bloqueios_agenda (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  funcionario_id BIGINT UNSIGNED NULL,
  data_hora_inicio DATETIME NOT NULL,
  data_hora_fim DATETIME NOT NULL,
  motivo VARCHAR(150) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_bloqueios_periodo (data_hora_inicio, data_hora_fim),
  INDEX idx_bloqueios_funcionario (funcionario_id),
  CONSTRAINT fk_bloqueios_funcionario
    FOREIGN KEY (funcionario_id) REFERENCES funcionarios (id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_bloqueios_intervalo CHECK (data_hora_fim > data_hora_inicio)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### Como executar no container `pet-house-mysql`

1. **Rodando direto via arquivo versionado (`database/migrations/001_create_initial_tables.sql`):**
```bash
docker exec -i pet-house-mysql mysql -u pet_house -ppet_house_pass pet_house < database/migrations/001_create_initial_tables.sql
```

2. **Ou abrindo o terminal interativo do MySQL dentro do container:**
```bash
docker exec -it pet-house-mysql mysql -u pet_house -ppet_house_pass pet_house
```
*(Caso tenha alterado `MYSQL_USER`, `MYSQL_PASSWORD` ou `MYSQL_DATABASE` no `.env`, ajuste os parâmetros acima de acordo.)*

3. **Para conferir as tabelas criadas:**
```bash
docker exec -it pet-house-mysql mysql -u pet_house -ppet_house_pass pet_house -e "SHOW TABLES;"
```

---

## 8. Ponto de Retomada (Estado Atual e Próximos Passos)

### Arquivos criados até este momento
- `docker-compose.yml` — definição do serviço `mysql` (`mysql:8.4`), volume `mysql_data` e rede `pet-house-network`.
- `.env.example` — modelo de variáveis de ambiente do MySQL.
- `.gitignore` — configurado para ignorar `.env`.
- `database/migrations/001_create_initial_tables.sql` — DDL inicial completo com as 10 tabelas do sistema.
- `CONTEXTO.md` — requisitos, decisões técnicas, modelagem e histórico do que já foi implementado.

### Próximos passos quando retomar
1. Executar `database/migrations/001_create_initial_tables.sql` no container `pet-house-mysql` e validar com `SHOW TABLES;`.
2. Avaliar se deseja mapear `./database/migrations:/docker-entrypoint-initdb.d:ro` no `docker-compose.yml` (para futuras instalações do zero) e/ou criar um script `002_...sql` com dados iniciais de `horarios_funcionamento`.
3. Estruturar o backend em **Node.js** (com *migrations*, API REST e regras de negócio como cálculo de horários vagos) e o frontend em **React.js**, integrando ambos no `docker-compose.yml`.
