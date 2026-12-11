# Contexto do Projeto — Sistema de Gerenciamento de Banho e Tosa

> **Status:** Levantamento inicial de requisitos (nenhum código, container ou estrutura de aplicação deve ser criado ou executado neste momento; arquivo salvo apenas para registro e consulta futura).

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
