-- =====================================================================
-- testes.sql - Roteiro de testes do tipo DATE (letra 'T') no UFFSDB
-- =====================================================================
--
-- COMO RODAR (de dentro da pasta Fonte/, depois de compilar com make):
--
--     sed '/^--/d' ../testes.sql | ./uffsdb
--
-- O lexer do UFFSDB não reconhece comentários "--". Por isso o sed remove
-- as linhas que começam com "--" antes de mandar os comandos ao programa.
-- Cada comando ocupa UMA linha, porque o UFFSDB analisa linha por linha.
--
-- Cada bloco abaixo traz o resultado ESPERADO. Compare com a saída.
-- O teste de persistência (bloco H) fica no final deste arquivo e é
-- feito numa segunda execução.
-- =====================================================================

-- Começa do zero: apaga o banco de teste se ele já existir.
-- Na primeira execução aparece "ERROR: database does not exist": é normal.
-- (A linha "ERROR: database already exists" bem no início da saída também é
-- normal: é o programa tentando recriar o banco padrão uffsdb.)
DROP DATABASE testedata;
CREATE DATABASE testedata;
\c testedata

-- ---------------------------------------------------------------------
-- A) CREATE TABLE com coluna date (alteração no parser)
-- Esperado: CREATE TABLE; no \t a coluna nascimento aparece como "date".
-- ---------------------------------------------------------------------
CREATE TABLE pessoa (id int primary key, nome varchar(20), salario double, nascimento date);
\t pessoa

-- ---------------------------------------------------------------------
-- B) INSERT válido nos dois formatos de entrada
-- Esperado: INSERT 0 1 em todos.
--   - bruno foi digitado em BR e aparece como 1995-03-15 (guardado em ISO);
--   - davi não informou data e fica NULL;
--   - edu usa colunas em ordem trocada;
--   - 2024-02-29 é aceito (2024 é ano bissexto).
-- ---------------------------------------------------------------------
INSERT INTO pessoa VALUES (1, 'ana', 10.5, '2000-05-20');
INSERT INTO pessoa VALUES (2, 'bruno', 20, '15/03/1995');
INSERT INTO pessoa (id, nome, nascimento) VALUES (3, 'carla', '2010-12-31');
INSERT INTO pessoa (nascimento, nome, id) VALUES ('1970-01-01', 'edu', 10);
INSERT INTO pessoa (id, nome) VALUES (4, 'davi');
INSERT INTO pessoa VALUES (9, 'bissexto', 1.0, '2024-02-29');
SELECT * FROM pessoa;

-- ---------------------------------------------------------------------
-- C) INSERT inválido: precisa dar erro e NÃO gravar nada
-- Esperado: os 4 primeiros dão "ERROR: invalid date ...";
--           o último (sem aspas) dá erro de tipo (expected: T, received: I);
--           o SELECT continua mostrando as mesmas 6 linhas.
-- ---------------------------------------------------------------------
INSERT INTO pessoa VALUES (5, 'x', 1.0, '2023-02-29');
INSERT INTO pessoa VALUES (6, 'x', 1.0, '2023-13-01');
INSERT INTO pessoa VALUES (7, 'x', 1.0, '2023-04-31');
INSERT INTO pessoa VALUES (8, 'x', 1.0, 'abc');
INSERT INTO pessoa VALUES (11, 'x', 1.0, 20230101);
SELECT * FROM pessoa;

-- ---------------------------------------------------------------------
-- D) Date na cláusula WHERE (requisito principal)
-- ---------------------------------------------------------------------
-- Esperado: ana, carla, bissexto
SELECT nome FROM pessoa WHERE nascimento > '1999-12-31';
-- Esperado: bruno (literal em formato BR)
SELECT nome FROM pessoa WHERE nascimento = '15/03/1995';
-- Esperado: carla, bissexto (literal do lado esquerdo)
SELECT nome FROM pessoa WHERE '2005-01-01' < nascimento;
-- Esperado: ana, bruno (intervalo com AND)
SELECT nome FROM pessoa WHERE nascimento >= '1995-03-15' AND nascimento <= '2001-01-01';
-- Esperado: bruno, carla, edu, bissexto (davi é NULL e não entra)
SELECT nome FROM pessoa WHERE nascimento != '2000-05-20';
-- Esperado: carla, edu (OR misturando date e int)
SELECT nome FROM pessoa WHERE nascimento < '1990-01-01' OR id = 3;
-- Esperado: ana, bruno (com parênteses)
SELECT nome FROM pessoa WHERE (nascimento > '1990-01-01') AND (nascimento < '2005-01-01');
-- Esperado: ERROR: invalid date (30 de fevereiro não existe)
SELECT nome FROM pessoa WHERE nascimento = '2023-02-30';
-- Esperado: "Operação entre tipos diferentes inválida." (date comparada com número),
-- repetida uma vez por linha da tabela, e 0 Rows (o WHERE avalia linha a linha)
SELECT nome FROM pessoa WHERE nascimento > 5;

-- ---------------------------------------------------------------------
-- E) Formato de exibição: SET DATESTYLE (o ';' é opcional)
-- Esperado: SET e datas como 20/05/2000; depois ERROR de valor inválido;
--           depois SET e datas de volta a 2000-05-20.
-- ---------------------------------------------------------------------
SET DATESTYLE BR;
SELECT * FROM pessoa;
SET DATESTYLE xyz
SET DATESTYLE ISO
SELECT * FROM pessoa;

-- ---------------------------------------------------------------------
-- F) UPDATE e DELETE
-- Esperado: o 1º UPDATE preenche a data do davi (que era NULL) usando o
--           formato BR; o SELECT seguinte mostra o davi;
--           o 2º UPDATE dá ERROR (31/02 não existe) e é abortado;
--           o DELETE remove carla e bissexto (2 linhas).
-- ---------------------------------------------------------------------
UPDATE pessoa SET nascimento = '01/01/1980' WHERE id = 4;
SELECT * FROM pessoa WHERE nascimento = '1980-01-01';
UPDATE pessoa SET nascimento = '1980-02-31' WHERE id = 4;
DELETE FROM pessoa WHERE nascimento > '2009-01-01';
SELECT * FROM pessoa;

-- ---------------------------------------------------------------------
-- G) Date como chave primária e estrangeira
-- Esperado: '01/01/2024' é a mesma data que '2024-01-01' -> chave duplicada;
--           agenda 1 referencia 25/12/2024, que existe em evento -> OK;
--           agenda 2 referencia uma data que não existe -> erro de FK.
-- ---------------------------------------------------------------------
CREATE TABLE evento (dia date primary key, descr varchar(10));
INSERT INTO evento VALUES ('2024-01-01', 'ano novo');
INSERT INTO evento VALUES ('01/01/2024', 'dup');
INSERT INTO evento VALUES ('2024-12-25', 'natal');
CREATE TABLE agenda (id int primary key, dia date references evento(dia));
INSERT INTO agenda VALUES (1, '25/12/2024');
INSERT INTO agenda VALUES (2, '2024-07-07');
SELECT * FROM evento;
SELECT * FROM agenda;

-- ---------------------------------------------------------------------
-- I) Regressão: os tipos antigos continuam funcionando como antes
-- Esperado: linha 1 e linha 2 no 1º SELECT; só a linha 2 no 2º.
-- Obs.: não teste "WHERE ((a + b) > (a * 2)) OR a > 2": esse comando
-- derruba o programa também no código ORIGINAL (bug antigo, seção 9
-- do relatório), não tem relação com o tipo date.
-- ---------------------------------------------------------------------
CREATE TABLE t1 (a int primary key, b int, c varchar(10), d double, e char);
INSERT INTO t1 VALUES (1, 2, 'x', 1.5, 'a');
INSERT INTO t1 VALUES (2, 1, 'y', 2.5, 'b');
SELECT * FROM t1 WHERE c = 'y' OR e = 'a';
SELECT * FROM t1 WHERE d > 2;

-- Sai do programa: o \q grava em disco as páginas alteradas.
\q

-- =====================================================================
-- H) PERSISTÊNCIA (segunda execução, depois de rodar o arquivo acima)
-- Rode isto de dentro de Fonte/:
--
--     printf '\\c testedata\nSELECT * FROM pessoa;\nSELECT * FROM evento WHERE dia = '"'"'2024-12-25'"'"';\n\\q\n' | ./uffsdb
--
-- ou abra ./uffsdb e digite à mão:
--     \c testedata
--     SELECT * FROM pessoa;
--     SELECT * FROM evento WHERE dia = '2024-12-25';
--
-- Esperado: os dados gravados na primeira execução continuam lá.
-- =====================================================================
