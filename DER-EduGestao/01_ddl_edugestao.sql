-- =============================================================
-- EduGestão - Script de criação das tabelas (DDL) - MySQL 8
-- =============================================================
CREATE DATABASE IF NOT EXISTS edugestao_db CHARACTER SET utf8mb4;
USE edugestao_db;

-- ---------- Tabelas independentes ----------
CREATE TABLE aluno (
  id_aluno        INT AUTO_INCREMENT PRIMARY KEY,
  ra              VARCHAR(20)  NOT NULL UNIQUE,
  nome            VARCHAR(100) NOT NULL,
  data_nascimento DATE         NOT NULL,
  cpf             CHAR(11)     UNIQUE,
  sexo            CHAR(1)      CHECK (sexo IN ('M','F','O')),
  telefone        VARCHAR(15),
  email           VARCHAR(100),
  logradouro      VARCHAR(100),
  numero          VARCHAR(10),
  bairro          VARCHAR(60),
  cidade          VARCHAR(60),
  uf              CHAR(2),
  cep             CHAR(8)
);

CREATE TABLE responsavel (
  id_responsavel INT AUTO_INCREMENT PRIMARY KEY,
  nome           VARCHAR(100) NOT NULL,
  cpf            CHAR(11)     NOT NULL UNIQUE,
  telefone       VARCHAR(15)  NOT NULL,
  email          VARCHAR(100)
);

CREATE TABLE professor (
  id_professor INT AUTO_INCREMENT PRIMARY KEY,
  nome         VARCHAR(100) NOT NULL,
  cpf          CHAR(11)     NOT NULL UNIQUE,
  telefone     VARCHAR(15),
  email        VARCHAR(100) NOT NULL,
  formacao     VARCHAR(100)
);

CREATE TABLE ano_letivo (
  id_ano_letivo INT AUTO_INCREMENT PRIMARY KEY,
  ano           SMALLINT NOT NULL UNIQUE,
  data_inicio   DATE     NOT NULL,
  data_fim      DATE     NOT NULL,
  CHECK (data_fim > data_inicio)
);

CREATE TABLE serie (
  id_serie     INT AUTO_INCREMENT PRIMARY KEY,
  nome         VARCHAR(30) NOT NULL,
  nivel_ensino VARCHAR(30) NOT NULL
);

CREATE TABLE disciplina (
  id_disciplina INT AUTO_INCREMENT PRIMARY KEY,
  nome          VARCHAR(60) NOT NULL UNIQUE,
  carga_horaria SMALLINT    CHECK (carga_horaria > 0)
);

-- ---------- Tabelas dependentes ----------
CREATE TABLE aluno_responsavel (
  id_aluno          INT         NOT NULL,
  id_responsavel    INT         NOT NULL,
  parentesco        VARCHAR(20) NOT NULL,
  responsavel_legal BOOLEAN     NOT NULL,
  PRIMARY KEY (id_aluno, id_responsavel),
  FOREIGN KEY (id_aluno)       REFERENCES aluno(id_aluno),
  FOREIGN KEY (id_responsavel) REFERENCES responsavel(id_responsavel)
);

CREATE TABLE periodo (
  id_periodo    INT AUTO_INCREMENT PRIMARY KEY,
  id_ano_letivo INT         NOT NULL,
  nome          VARCHAR(30) NOT NULL,
  data_inicio   DATE,
  data_fim      DATE,
  fechado       BOOLEAN     NOT NULL DEFAULT FALSE,
  FOREIGN KEY (id_ano_letivo) REFERENCES ano_letivo(id_ano_letivo)
);

CREATE TABLE serie_disciplina (
  id_serie            INT      NOT NULL,
  id_disciplina       INT      NOT NULL,
  carga_horaria_anual SMALLINT NOT NULL,
  PRIMARY KEY (id_serie, id_disciplina),
  FOREIGN KEY (id_serie)      REFERENCES serie(id_serie),
  FOREIGN KEY (id_disciplina) REFERENCES disciplina(id_disciplina)
);

CREATE TABLE turma (
  id_turma      INT AUTO_INCREMENT PRIMARY KEY,
  id_ano_letivo INT         NOT NULL,
  id_serie      INT         NOT NULL,
  nome          VARCHAR(20) NOT NULL,
  turno         ENUM('manha','tarde','noite') NOT NULL,
  capacidade    SMALLINT    NOT NULL CHECK (capacidade > 0),
  UNIQUE (id_ano_letivo, nome),
  FOREIGN KEY (id_ano_letivo) REFERENCES ano_letivo(id_ano_letivo),
  FOREIGN KEY (id_serie)      REFERENCES serie(id_serie)
);

CREATE TABLE turma_disciplina (
  id_turma_disciplina INT AUTO_INCREMENT PRIMARY KEY,
  id_turma            INT NOT NULL,
  id_disciplina       INT NOT NULL,
  id_professor        INT NOT NULL,
  UNIQUE (id_turma, id_disciplina),
  FOREIGN KEY (id_turma)      REFERENCES turma(id_turma),
  FOREIGN KEY (id_disciplina) REFERENCES disciplina(id_disciplina),
  FOREIGN KEY (id_professor)  REFERENCES professor(id_professor)
);

CREATE TABLE matricula (
  id_matricula   INT AUTO_INCREMENT PRIMARY KEY,
  numero         VARCHAR(20) NOT NULL UNIQUE,
  id_aluno       INT         NOT NULL,
  id_turma       INT         NOT NULL,
  data_matricula DATE        NOT NULL,
  situacao       ENUM('ativa','transferida','cancelada','concluida') NOT NULL DEFAULT 'ativa',
  data_situacao  DATE,
  motivo         VARCHAR(200),
  FOREIGN KEY (id_aluno) REFERENCES aluno(id_aluno),
  FOREIGN KEY (id_turma) REFERENCES turma(id_turma)
);

CREATE TABLE aula (
  id_aula             INT AUTO_INCREMENT PRIMARY KEY,
  id_turma_disciplina INT     NOT NULL,
  data_aula           DATE    NOT NULL,
  qtd_aulas           TINYINT NOT NULL DEFAULT 1 CHECK (qtd_aulas > 0),
  conteudo            TEXT,
  UNIQUE (id_turma_disciplina, data_aula),
  FOREIGN KEY (id_turma_disciplina) REFERENCES turma_disciplina(id_turma_disciplina)
);

CREATE TABLE frequencia (
  id_aula      INT     NOT NULL,
  id_matricula INT     NOT NULL,
  presente     BOOLEAN NOT NULL,
  PRIMARY KEY (id_aula, id_matricula),
  FOREIGN KEY (id_aula)      REFERENCES aula(id_aula),
  FOREIGN KEY (id_matricula) REFERENCES matricula(id_matricula)
);

CREATE TABLE avaliacao (
  id_avaliacao        INT AUTO_INCREMENT PRIMARY KEY,
  id_turma_disciplina INT          NOT NULL,
  id_periodo          INT          NOT NULL,
  descricao           VARCHAR(60)  NOT NULL,
  data_avaliacao      DATE         NOT NULL,
  peso                DECIMAL(4,2) NOT NULL CHECK (peso > 0),
  FOREIGN KEY (id_turma_disciplina) REFERENCES turma_disciplina(id_turma_disciplina),
  FOREIGN KEY (id_periodo)          REFERENCES periodo(id_periodo)
);

CREATE TABLE nota (
  id_avaliacao INT NOT NULL,
  id_matricula INT NOT NULL,
  valor        DECIMAL(4,2) CHECK (valor BETWEEN 0 AND 10),
  PRIMARY KEY (id_avaliacao, id_matricula),
  FOREIGN KEY (id_avaliacao) REFERENCES avaliacao(id_avaliacao),
  FOREIGN KEY (id_matricula) REFERENCES matricula(id_matricula)
);
