-- =============================================================
-- EduGestão - Atualizações (UPDATE)
-- Todas as instruções usam WHERE com a chave primária (ou chave
-- composta) para afetar somente o registro desejado.
-- =============================================================
USE edugestao_db;

-- -------------------------------------------------------------
-- UPDATE 1 - Lançamento de nota pendente
-- Lucas Ferreira (matrícula 4) entregou o Trabalho de Matemática
-- (avaliação 2) atrasado. A nota estava NULL e é lançada agora.
-- O filtro "valor IS NULL" impede sobrescrever uma nota já lançada.
-- -------------------------------------------------------------
UPDATE nota
SET valor = 7.00
WHERE id_avaliacao = 2
  AND id_matricula = 4
  AND valor IS NULL;

-- -------------------------------------------------------------
-- UPDATE 2 - Atualização cadastral de responsável
-- Sandra Rocha (id 5) trocou de telefone e informou um e-mail.
-- -------------------------------------------------------------
UPDATE responsavel
SET telefone = '51998887777',
    email    = 'sandra.rocha@email.com'
WHERE id_responsavel = 5;

-- -------------------------------------------------------------
-- UPDATE 3 - Fechamento do 1º bimestre pela coordenação
-- Após todas as notas lançadas, o período é bloqueado para edição.
-- O filtro "fechado = FALSE" evita reprocessar um período já fechado.
-- -------------------------------------------------------------
UPDATE periodo
SET fechado = TRUE
WHERE id_periodo = 1
  AND fechado = FALSE;

-- -------------------------------------------------------------
-- UPDATE 4 - Troca de professor em uma disciplina da turma
-- Ciências do 7º A (oferta 7) passa do professor Rafael (id 3) para
-- a professora Juliana (id 4). Apenas a oferta indicada é alterada.
-- -------------------------------------------------------------
UPDATE turma_disciplina
SET id_professor = 4
WHERE id_turma_disciplina = 7;

-- Conferência
SELECT id_avaliacao, id_matricula, valor FROM nota WHERE id_avaliacao = 2 AND id_matricula = 4;
SELECT id_responsavel, nome, telefone, email FROM responsavel WHERE id_responsavel = 5;
SELECT id_periodo, nome, fechado FROM periodo WHERE id_periodo = 1;
