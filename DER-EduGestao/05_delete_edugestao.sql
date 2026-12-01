-- =============================================================
-- EduGestão - Exclusões seguras (DELETE)
-- Regras observadas:
--  * Toda exclusão usa WHERE com chave primária ou filtro preciso.
--  * Registros "filhos" (com FK) são excluídos antes do "pai".
--  * Matrículas e alunos NUNCA são excluídos: transferências e
--    cancelamentos alteram a situação, preservando o histórico.
-- =============================================================
USE edugestao_db;

-- -------------------------------------------------------------
-- DELETE 1 - Aula registrada por engano (aula 12, Português 7º A)
-- A tabela frequencia referencia aula (FK id_aula). Por isso as
-- presenças daquela aula são removidas primeiro, depois a aula.
-- -------------------------------------------------------------
DELETE FROM frequencia
WHERE id_aula = 12;

DELETE FROM aula
WHERE id_aula = 12;

-- -------------------------------------------------------------
-- DELETE 2 - Avaliação cancelada (avaliação 8, Redação do 7º A)
-- A tabela nota referencia avaliacao (FK id_avaliacao). As notas
-- dessa avaliação são removidas antes da própria avaliação.
-- -------------------------------------------------------------
DELETE FROM nota
WHERE id_avaliacao = 8;

DELETE FROM avaliacao
WHERE id_avaliacao = 8;

-- -------------------------------------------------------------
-- DELETE 3 - Remoção de vínculo de responsável não legal
-- O pai de Ana Souza (responsável 2) deixa de ser contato da escola
-- para essa aluna. Apenas o vínculo é removido; o cadastro do
-- responsável continua, pois ele segue vinculado ao filho Bruno.
-- O filtro responsavel_legal = FALSE impede remover o responsável legal.
-- -------------------------------------------------------------
DELETE FROM aluno_responsavel
WHERE id_aluno = 1
  AND id_responsavel = 2
  AND responsavel_legal = FALSE;

-- -------------------------------------------------------------
-- DELETE 4 - Oferta de disciplina criada sem uso
-- História do 7º A (oferta 8) foi cadastrada por engano. Ela só é
-- excluída se não houver aulas nem avaliações vinculadas,
-- garantindo que nenhuma FK fique órfã.
-- -------------------------------------------------------------
DELETE FROM turma_disciplina
WHERE id_turma_disciplina = 8
  AND NOT EXISTS (SELECT 1 FROM aula      au WHERE au.id_turma_disciplina = 8)
  AND NOT EXISTS (SELECT 1 FROM avaliacao av WHERE av.id_turma_disciplina = 8);

-- Conferência
SELECT COUNT(*) AS aulas_restantes      FROM aula;
SELECT COUNT(*) AS avaliacoes_restantes FROM avaliacao;
SELECT * FROM aluno_responsavel WHERE id_aluno = 1;
