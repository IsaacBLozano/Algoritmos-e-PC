-- =============================================================
-- EduGestão - Script de povoamento (INSERT)
-- Ordem: tabelas independentes primeiro, depois as dependentes,
-- respeitando as chaves estrangeiras (FK) do modelo lógico.
-- IDs informados explicitamente para facilitar a leitura das FKs.
-- =============================================================
USE edugestao_db;

-- -------------------------------------------------------------
-- BLOCO 1 - ENTIDADES INDEPENDENTES (sem chaves estrangeiras)
-- -------------------------------------------------------------

-- 1.1 Ano letivo de referência da carga de dados
INSERT INTO ano_letivo (id_ano_letivo, ano, data_inicio, data_fim) VALUES
(1, 2026, '2026-02-02', '2026-12-11');

-- 1.2 Séries oferecidas pela escola (Ensino Fundamental II)
INSERT INTO serie (id_serie, nome, nivel_ensino) VALUES
(1, '6º ano', 'Fundamental II'),
(2, '7º ano', 'Fundamental II');

-- 1.3 Disciplinas do currículo (carga horária anual de referência)
INSERT INTO disciplina (id_disciplina, nome, carga_horaria) VALUES
(1, 'Matemática', 200),
(2, 'Língua Portuguesa', 200),
(3, 'Ciências', 120),
(4, 'História', 80);

-- 1.4 Corpo docente
INSERT INTO professor (id_professor, nome, cpf, telefone, email, formacao) VALUES
(1, 'Carlos Mendes',   '11122233344', '51991110001', 'carlos.mendes@edugestao.edu',  'Licenciatura em Matemática'),
(2, 'Fernanda Alves',  '22233344455', '51991110002', 'fernanda.alves@edugestao.edu', 'Licenciatura em Letras'),
(3, 'Rafael Costa',    '33344455566', '51991110003', 'rafael.costa@edugestao.edu',   'Licenciatura em Ciências Biológicas'),
(4, 'Juliana Martins', '44455566677', '51991110004', 'juliana.martins@edugestao.edu','Licenciatura em História');

-- 1.5 Responsáveis (um responsável pode ter mais de um aluno: irmãos)
INSERT INTO responsavel (id_responsavel, nome, cpf, telefone, email) VALUES
(1, 'Carla Souza',     '55566677788', '51992220001', 'carla.souza@email.com'),
(2, 'Marcos Souza',    '55566677799', '51992220002', 'marcos.souza@email.com'),
(3, 'Patrícia Lima',   '66677788899', '51992220003', 'patricia.lima@email.com'),
(4, 'Roberto Alves',   '77788899900', '51992220004', 'roberto.alves@email.com'),
(5, 'Sandra Rocha',    '88899900011', '51992220005', NULL),
(6, 'Luiz Ferreira',   '99900011122', '51992220006', 'luiz.ferreira@email.com');

-- 1.6 Alunos (CPF opcional para alunos menores; endereço já atomizado - 1FN)
INSERT INTO aluno (id_aluno, ra, nome, data_nascimento, cpf, sexo, telefone, email,
                   logradouro, numero, bairro, cidade, uf, cep) VALUES
(1, '2026001', 'Ana Souza',      '2014-03-15', NULL,          'F', NULL,          NULL,                  'Rua das Flores',   '120', 'Centro',     'Porto Alegre', 'RS', '90010000'),
(2, '2026002', 'Bruno Souza',    '2013-07-22', NULL,          'M', NULL,          NULL,                  'Rua das Flores',   '120', 'Centro',     'Porto Alegre', 'RS', '90010000'),
(3, '2026003', 'João Lima',      '2014-01-10', '12312312300', 'M', '51993330003', NULL,                  'Av. Ipiranga',     '450', 'Azenha',     'Porto Alegre', 'RS', '90160090'),
(4, '2026004', 'Maria Alves',    '2014-09-05', NULL,          'F', NULL,          NULL,                  'Rua Vigário José', '88',  'Petrópolis', 'Porto Alegre', 'RS', '90460000'),
(5, '2026005', 'Pedro Rocha',    '2013-02-28', '32132132100', 'M', '51993330005', 'pedro.r@email.com',   'Rua Padre Chagas', '15',  'Moinhos',    'Porto Alegre', 'RS', '90570080'),
(6, '2026006', 'Lucas Ferreira', '2013-11-12', NULL,          'M', NULL,          NULL,                  'Rua Lima e Silva', '300', 'Cidade Baixa','Porto Alegre', 'RS', '90050100'),
(7, '2026007', 'Beatriz Lima',   '2013-05-30', NULL,          'F', NULL,          NULL,                  'Av. Ipiranga',     '450', 'Azenha',     'Porto Alegre', 'RS', '90160090'),
(8, '2026008', 'Gabriel Santos', '2013-08-18', NULL,          'M', NULL,          NULL,                  'Rua Garibaldi',    '70',  'Bom Fim',    'Porto Alegre', 'RS', '90035050');

-- -------------------------------------------------------------
-- BLOCO 2 - ESTRUTURA ACADÊMICA (depende de ano, série, disciplina)
-- -------------------------------------------------------------

-- 2.1 Bimestres do ano letivo 2026 (FK id_ano_letivo)
INSERT INTO periodo (id_periodo, id_ano_letivo, nome, data_inicio, data_fim, fechado) VALUES
(1, 1, '1º Bimestre', '2026-02-02', '2026-04-17', FALSE),
(2, 1, '2º Bimestre', '2026-04-20', '2026-07-03', FALSE),
(3, 1, '3º Bimestre', '2026-07-27', '2026-09-30', FALSE),
(4, 1, '4º Bimestre', '2026-10-01', '2026-12-11', FALSE);

-- 2.2 Matriz curricular: disciplinas de cada série (associativa N:M)
INSERT INTO serie_disciplina (id_serie, id_disciplina, carga_horaria_anual) VALUES
(1, 1, 200), (1, 2, 200), (1, 3, 120), (1, 4, 80),
(2, 1, 200), (2, 2, 200), (2, 3, 120), (2, 4, 80);

-- 2.3 Turmas de 2026 (FK id_ano_letivo e id_serie)
INSERT INTO turma (id_turma, id_ano_letivo, id_serie, nome, turno, capacidade) VALUES
(1, 1, 1, '6º A', 'manha', 30),
(2, 1, 2, '7º A', 'tarde', 30);

-- 2.4 Oferta de disciplinas por turma com o professor responsável
--     (FK id_turma, id_disciplina, id_professor)
INSERT INTO turma_disciplina (id_turma_disciplina, id_turma, id_disciplina, id_professor) VALUES
(1, 1, 1, 1),  -- 6º A - Matemática        - Carlos
(2, 1, 2, 2),  -- 6º A - Língua Portuguesa - Fernanda
(3, 1, 3, 3),  -- 6º A - Ciências          - Rafael
(4, 1, 4, 4),  -- 6º A - História          - Juliana
(5, 2, 1, 1),  -- 7º A - Matemática        - Carlos
(6, 2, 2, 2),  -- 7º A - Língua Portuguesa - Fernanda
(7, 2, 3, 3),  -- 7º A - Ciências          - Rafael
(8, 2, 4, 4);  -- 7º A - História          - Juliana

-- -------------------------------------------------------------
-- BLOCO 3 - VÍNCULOS E MATRÍCULAS (depende de aluno, responsável, turma)
-- -------------------------------------------------------------

-- 3.1 Vínculo aluno x responsável (associativa N:M)
--     Ana e Bruno são irmãos e compartilham os responsáveis 1 e 2
INSERT INTO aluno_responsavel (id_aluno, id_responsavel, parentesco, responsavel_legal) VALUES
(1, 1, 'Mãe', TRUE),
(1, 2, 'Pai', FALSE),
(2, 1, 'Mãe', TRUE),
(2, 2, 'Pai', FALSE),
(3, 3, 'Mãe', TRUE),
(7, 3, 'Mãe', TRUE),
(4, 4, 'Pai', TRUE),
(5, 5, 'Mãe', TRUE),
(6, 6, 'Pai', TRUE),
(8, 6, 'Tio', TRUE);

-- 3.2 Matrículas 2026 (FK id_aluno e id_turma)
--     Alunos 1, 3, 4 e 6 no 6º A; alunos 2, 5, 7 e 8 no 7º A.
--     A matrícula 8 foi transferida: o registro é mantido para o histórico.
INSERT INTO matricula (id_matricula, numero, id_aluno, id_turma, data_matricula, situacao, data_situacao, motivo) VALUES
(1, 'MAT-2026-001', 1, 1, '2026-01-15', 'ativa',       NULL,         NULL),
(2, 'MAT-2026-002', 3, 1, '2026-01-15', 'ativa',       NULL,         NULL),
(3, 'MAT-2026-003', 4, 1, '2026-01-16', 'ativa',       NULL,         NULL),
(4, 'MAT-2026-004', 6, 1, '2026-01-20', 'ativa',       NULL,         NULL),
(5, 'MAT-2026-005', 2, 2, '2026-01-15', 'ativa',       NULL,         NULL),
(6, 'MAT-2026-006', 5, 2, '2026-01-18', 'ativa',       NULL,         NULL),
(7, 'MAT-2026-007', 7, 2, '2026-01-18', 'ativa',       NULL,         NULL),
(8, 'MAT-2026-008', 8, 2, '2026-01-22', 'transferida', '2026-03-10', 'Mudança de cidade da família');

-- -------------------------------------------------------------
-- BLOCO 4 - AULAS E FREQUÊNCIA (depende de turma_disciplina e matrícula)
-- -------------------------------------------------------------

-- 4.1 Aulas ministradas em fevereiro (FK id_turma_disciplina)
INSERT INTO aula (id_aula, id_turma_disciplina, data_aula, qtd_aulas, conteudo) VALUES
(1,  1, '2026-02-10', 2, 'Números naturais e sistema de numeração decimal'),
(2,  1, '2026-02-17', 2, 'Operações com números naturais'),
(3,  1, '2026-02-24', 2, 'Múltiplos e divisores'),
(4,  2, '2026-02-11', 2, 'Gêneros textuais: narrativa'),
(5,  2, '2026-02-18', 2, 'Substantivos e adjetivos'),
(6,  2, '2026-02-25', 2, 'Produção de texto narrativo'),
(7,  5, '2026-02-10', 2, 'Números inteiros'),
(8,  5, '2026-02-17', 2, 'Operações com números inteiros'),
(9,  5, '2026-02-24', 2, 'Frações e números racionais'),
(10, 6, '2026-02-11', 2, 'Gêneros textuais: notícia'),
(11, 6, '2026-02-18', 2, 'Verbos: tempos e modos'),
(12, 6, '2026-02-25', 2, 'Interpretação de texto jornalístico');

-- 4.2 Frequência por aula e matrícula (associativa N:M; TRUE = presente)
--     Aulas 1 a 6: 6º A (matrículas 1 a 4)
INSERT INTO frequencia (id_aula, id_matricula, presente) VALUES
(1, 1, TRUE), (1, 2, TRUE),  (1, 3, TRUE), (1, 4, TRUE),
(2, 1, TRUE), (2, 2, FALSE), (2, 3, TRUE), (2, 4, TRUE),
(3, 1, TRUE), (3, 2, FALSE), (3, 3, TRUE), (3, 4, FALSE),
(4, 1, TRUE), (4, 2, TRUE),  (4, 3, TRUE), (4, 4, TRUE),
(5, 1, TRUE), (5, 2, FALSE), (5, 3, TRUE), (5, 4, TRUE),
(6, 1, TRUE), (6, 2, TRUE),  (6, 3, FALSE),(6, 4, TRUE);

--     Aulas 7 a 12: 7º A (matrículas 5 a 8; a 8 ainda ativa em fevereiro)
INSERT INTO frequencia (id_aula, id_matricula, presente) VALUES
(7,  5, TRUE), (7,  6, TRUE),  (7,  7, TRUE), (7,  8, TRUE),
(8,  5, TRUE), (8,  6, TRUE),  (8,  7, TRUE), (8,  8, FALSE),
(9,  5, TRUE), (9,  6, FALSE), (9,  7, TRUE), (9,  8, TRUE),
(10, 5, TRUE), (10, 6, TRUE),  (10, 7, TRUE), (10, 8, TRUE),
(11, 5, FALSE),(11, 6, TRUE),  (11, 7, TRUE), (11, 8, FALSE),
(12, 5, TRUE), (12, 6, TRUE),  (12, 7, TRUE), (12, 8, TRUE);

-- -------------------------------------------------------------
-- BLOCO 5 - AVALIAÇÕES E NOTAS (depende de turma_disciplina, período e matrícula)
-- -------------------------------------------------------------

-- 5.1 Avaliações do 1º bimestre (pesos somam 10 por disciplina)
INSERT INTO avaliacao (id_avaliacao, id_turma_disciplina, id_periodo, descricao, data_avaliacao, peso) VALUES
(1, 1, 1, 'Prova 1',   '2026-03-25', 6.00),  -- 6º A Matemática
(2, 1, 1, 'Trabalho',  '2026-04-08', 4.00),
(3, 2, 1, 'Prova 1',   '2026-03-26', 6.00),  -- 6º A Português
(4, 2, 1, 'Redação',   '2026-04-09', 4.00),
(5, 5, 1, 'Prova 1',   '2026-03-25', 6.00),  -- 7º A Matemática
(6, 5, 1, 'Trabalho',  '2026-04-08', 4.00),
(7, 6, 1, 'Prova 1',   '2026-03-26', 6.00),  -- 7º A Português
(8, 6, 1, 'Redação',   '2026-04-09', 4.00);

-- 5.2 Notas (associativa N:M; escala 0 a 10; NULL = não realizou)
--     A matrícula 8 não recebe notas: foi transferida antes das avaliações.
INSERT INTO nota (id_avaliacao, id_matricula, valor) VALUES
-- 6º A - Matemática
(1, 1, 8.50), (1, 2, 5.00), (1, 3, 9.00), (1, 4, 6.50),
(2, 1, 9.00), (2, 2, 6.00), (2, 3, 8.00), (2, 4, NULL),
-- 6º A - Português
(3, 1, 7.50), (3, 2, 6.50), (3, 3, 9.50), (3, 4, 7.00),
(4, 1, 8.00), (4, 2, 5.50), (4, 3, 9.00), (4, 4, 7.50),
-- 7º A - Matemática
(5, 5, 7.00), (5, 6, 4.50), (5, 7, 8.50),
(6, 5, 8.00), (6, 6, 6.00), (6, 7, 9.00),
-- 7º A - Português
(7, 5, 6.50), (7, 6, 5.50), (7, 7, 9.00),
(8, 5, 7.50), (8, 6, 6.00), (8, 7, 8.50);

-- -------------------------------------------------------------
-- CONFERÊNCIA (opcional): quantidade de registros por tabela
-- -------------------------------------------------------------
SELECT 'aluno' AS tabela, COUNT(*) AS total FROM aluno
UNION ALL SELECT 'responsavel', COUNT(*) FROM responsavel
UNION ALL SELECT 'matricula',   COUNT(*) FROM matricula
UNION ALL SELECT 'frequencia',  COUNT(*) FROM frequencia
UNION ALL SELECT 'nota',        COUNT(*) FROM nota;
