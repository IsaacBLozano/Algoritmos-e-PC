# EduGestão – Sistema de Gestão Escolar

## Descrição
O **EduGestão** é o banco de dados de um sistema de gestão escolar para escolas de ensino básico. Ele centraliza as informações de alunos, responsáveis, professores, turmas, disciplinas, matrículas, notas e frequência, substituindo registros dispersos em papel e planilhas.

**Atores:** Secretaria, Coordenação Pedagógica, Professor, Aluno e Responsável.

**Fora do escopo:** financeiro, RH, biblioteca, transporte, comunicação e grade de horários.

## Modelo de dados
Modelo lógico normalizado até a **3FN**, com 16 tabelas:

| Grupo | Tabelas |
|---|---|
| Pessoas | `aluno`, `responsavel`, `aluno_responsavel`, `professor` |
| Estrutura acadêmica | `ano_letivo`, `periodo`, `serie`, `disciplina`, `serie_disciplina`, `turma`, `turma_disciplina` |
| Vida escolar | `matricula`, `aula`, `frequencia`, `avaliacao`, `nota` |

- Relações N:M resolvidas por tabelas associativas: `aluno_responsavel`, `serie_disciplina`, `frequencia` e `nota`.
- Notas e frequência ligadas à **matrícula** (e não ao aluno), preservando o histórico em transferências.
- Médias, faltas e vagas **não são armazenadas**: são calculadas por consulta.
- Diagrama: `DER_EduGestao_final.png`.

## Pré-requisitos
- **MySQL 8.0+** (testado também em MariaDB 10.11)
- **MySQL Workbench 8.0** ou cliente de linha de comando `mysql`
- Usuário com permissão para `CREATE DATABASE`
- Codificação **UTF-8** (o banco usa `utf8mb4` para acentuação)

## Estrutura dos arquivos
```
DER-EduGestao/
├── README.md                  # Este manual
├── DER_EduGestao_final.png    # Diagrama Entidade-Relacionamento (3FN)
├── 01_ddl_edugestao.sql       # Criação do banco e das 16 tabelas
├── 02_insert_edugestao.sql    # Carga de dados de teste
├── 03_select_edugestao.sql    # Consultas com JOIN, WHERE, ORDER BY, LIMIT
├── 04_update_edugestao.sql    # Atualizações com WHERE seguro
└── 05_delete_edugestao.sql    # Exclusões respeitando as FKs
```

## Instruções de execução
Execute os scripts **na ordem numérica**. Cada um depende do anterior.

1. **Criação do schema** – `01_ddl_edugestao.sql`
   Cria o banco `edugestao_db` e as tabelas com PK, FK, UNIQUE e CHECK. As tabelas independentes são criadas antes das dependentes.
2. **Carga de dados** – `02_insert_edugestao.sql`
   Povoa as tabelas em 5 blocos, respeitando a hierarquia das FKs: 8 alunos, 6 responsáveis, 4 professores, 2 turmas, 8 matrículas, 12 aulas, 48 registros de frequência, 8 avaliações e 28 notas. Termina com um `SELECT` de conferência.
3. **Testes de consulta** – `03_select_edugestao.sql`
   Lista de chamada, boletim com média ponderada, ranking de faltas, notas abaixo da média e responsáveis por aluno.
4. **Atualizações** – `04_update_edugestao.sql`
   Lançamento de nota pendente, atualização cadastral, fechamento de bimestre e troca de professor.
5. **Exclusões** – `05_delete_edugestao.sql`
   Remove registros filhos antes dos pais (ex.: `frequencia` antes de `aula`). Alunos e matrículas nunca são excluídos.

> Os scripts 04 e 05 **alteram os dados**. Rode o 03 antes deles para ver os resultados da carga original.

### Pelo MySQL Workbench
1. Conecte em `localhost:3306` com seu usuário.
2. *File > Open SQL Script* e abra o `01_ddl_edugestao.sql`.
3. Execute com o raio (`Ctrl+Shift+Enter`).
4. Repita para os scripts 02 a 05, nessa ordem.

### Pelo terminal
```bash
mysql -u root -p < 01_ddl_edugestao.sql
mysql -u root -p < 02_insert_edugestao.sql
mysql -u root -p edugestao_db < 03_select_edugestao.sql
```

## Reiniciar o ambiente
Para voltar ao estado inicial, apague o banco e execute novamente a partir do passo 1:
```sql
DROP DATABASE IF EXISTS edugestao_db;
```

## Regras de negócio implementadas
- RA, CPF e número da matrícula são únicos.
- Notas entre 0 e 10; `NULL` indica avaliação não realizada.
- Uma disciplina por turma tem um único professor (`UNIQUE (id_turma, id_disciplina)`).
- Uma aula por disciplina e data na turma (`UNIQUE (id_turma_disciplina, data_aula)`).
- Situação da matrícula restrita a `ativa`, `transferida`, `cancelada` e `concluida`.
- Regras que dependem de várias tabelas (uma matrícula ativa por ano, capacidade da turma, bloqueio após fechamento do período) ficam a cargo da aplicação ou de gatilhos futuros.
