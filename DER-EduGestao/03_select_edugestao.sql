-- =============================================================
-- EduGestão - Consultas exploratórias (SELECT)
-- =============================================================
USE edugestao_db;

-- -------------------------------------------------------------
-- CONSULTA 1 - Lista de chamada do 6º A (alunos com matrícula ativa)
-- JOIN: matricula -> aluno -> turma | WHERE: turma e situação
-- ORDER BY: nome do aluno | LIMIT: tamanho máximo da lista
-- -------------------------------------------------------------
SELECT a.ra,
       a.nome         AS aluno,
       t.nome         AS turma,
       m.numero       AS matricula
FROM matricula m
INNER JOIN aluno a ON a.id_aluno = m.id_aluno
INNER JOIN turma t ON t.id_turma = m.id_turma
WHERE t.nome = '6º A'
  AND m.situacao = 'ativa'
ORDER BY a.nome
LIMIT 30;

-- -------------------------------------------------------------
-- CONSULTA 2 - Boletim do 1º bimestre: média ponderada por aluno e disciplina
-- JOIN: nota -> avaliacao -> turma_disciplina -> disciplina, matricula -> aluno
-- WHERE: período | GROUP BY + média ponderada (nota não lançada conta como 0)
-- ORDER BY: turma, aluno e disciplina
-- -------------------------------------------------------------
SELECT a.nome                                         AS aluno,
       t.nome                                         AS turma,
       d.nome                                         AS disciplina,
       ROUND(SUM(COALESCE(n.valor, 0) * av.peso) / SUM(av.peso), 2) AS media_bimestre
FROM nota n
INNER JOIN avaliacao        av ON av.id_avaliacao        = n.id_avaliacao
INNER JOIN periodo          p  ON p.id_periodo           = av.id_periodo
INNER JOIN turma_disciplina td ON td.id_turma_disciplina = av.id_turma_disciplina
INNER JOIN disciplina       d  ON d.id_disciplina        = td.id_disciplina
INNER JOIN matricula        m  ON m.id_matricula         = n.id_matricula
INNER JOIN aluno            a  ON a.id_aluno             = m.id_aluno
INNER JOIN turma            t  ON t.id_turma             = m.id_turma
WHERE p.nome = '1º Bimestre'
GROUP BY a.nome, t.nome, d.nome
ORDER BY t.nome, a.nome, d.nome
LIMIT 50;

-- -------------------------------------------------------------
-- CONSULTA 3 - Alunos com mais faltas (relatório para a coordenação)
-- JOIN: frequencia -> matricula -> aluno -> turma | WHERE: apenas faltas
-- GROUP BY: aluno | ORDER BY: total de faltas decrescente | LIMIT: top 5
-- -------------------------------------------------------------
SELECT a.nome                 AS aluno,
       t.nome                 AS turma,
       COUNT(*)               AS registros_falta,
       SUM(au.qtd_aulas)      AS aulas_perdidas
FROM frequencia f
INNER JOIN aula      au ON au.id_aula     = f.id_aula
INNER JOIN matricula m  ON m.id_matricula = f.id_matricula
INNER JOIN aluno     a  ON a.id_aluno     = m.id_aluno
INNER JOIN turma     t  ON t.id_turma     = m.id_turma
WHERE f.presente = FALSE
GROUP BY a.nome, t.nome
ORDER BY aulas_perdidas DESC, a.nome
LIMIT 5;

-- -------------------------------------------------------------
-- CONSULTA 4 - Notas abaixo da média (6,0) ou não lançadas
-- JOIN: nota -> avaliacao -> turma_disciplina -> disciplina/professor
-- WHERE: valor < 6 ou nulo | ORDER BY: nota crescente | LIMIT: 10
-- -------------------------------------------------------------
SELECT a.nome            AS aluno,
       d.nome            AS disciplina,
       av.descricao      AS avaliacao,
       n.valor           AS nota,
       pr.nome           AS professor
FROM nota n
INNER JOIN avaliacao        av ON av.id_avaliacao        = n.id_avaliacao
INNER JOIN turma_disciplina td ON td.id_turma_disciplina = av.id_turma_disciplina
INNER JOIN disciplina       d  ON d.id_disciplina        = td.id_disciplina
INNER JOIN professor        pr ON pr.id_professor        = td.id_professor
INNER JOIN matricula        m  ON m.id_matricula         = n.id_matricula
INNER JOIN aluno            a  ON a.id_aluno             = m.id_aluno
WHERE n.valor < 6.0 OR n.valor IS NULL
ORDER BY n.valor IS NULL DESC, n.valor ASC
LIMIT 10;

-- -------------------------------------------------------------
-- CONSULTA 5 - Responsáveis legais e seus alunos com matrícula ativa
-- JOIN: responsavel -> aluno_responsavel -> aluno -> matricula -> turma
-- WHERE: responsável legal e matrícula ativa | ORDER BY: responsável | LIMIT
-- -------------------------------------------------------------
SELECT r.nome        AS responsavel,
       r.telefone,
       ar.parentesco,
       a.nome        AS aluno,
       t.nome        AS turma
FROM responsavel r
INNER JOIN aluno_responsavel ar ON ar.id_responsavel = r.id_responsavel
INNER JOIN aluno             a  ON a.id_aluno        = ar.id_aluno
INNER JOIN matricula         m  ON m.id_aluno        = a.id_aluno
INNER JOIN turma             t  ON t.id_turma        = m.id_turma
WHERE ar.responsavel_legal = TRUE
  AND m.situacao = 'ativa'
ORDER BY r.nome, a.nome
LIMIT 20;
