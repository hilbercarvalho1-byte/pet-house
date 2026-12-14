-- Migration: 001_create_initial_tables.sql
-- Descrição: Criação da estrutura inicial de tabelas do sistema Pet House (Banho e Tosa)
-- Compatibilidade: MySQL 8.4 (InnoDB, utf8mb4_unicode_ci)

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
