#pragma once

#include "types.h"

#define LOGICO 1
#define RELACIONAL 2
#define SINAL 3
#define ARITIMETICO 4
#define ABRE_PARENT 5
#define FECHA_PARENT 6
#define STRING 7
#define OBJETO 8
#define VALUE_NUMBER 9
#define BOOLEANO 10
#define NULLA 11

// Prototipos atualizados para refletir Expressao.c
char precedArit(int id);
int operador(int id);
void *converter(char tipo, char *valor);
void substitui(Lista *l, tupla *tuple);
Lista *resArit(Lista *l, tupla *tuple);
inf_where *opArit(Lista *l, tupla *tuple);
void aritPosfixa(Lista *l, tupla *tuple, Lista *novaExp);
column *buscaColuna(tupla *tuple, char *str);
Lista *relacoes(Lista *l);
char logPosfixa(Lista *l);
char opLog(Lista *l);
char precedLog(char *);

/*
  Percorre os tokens do WHERE e, para cada literal string comparado diretamente com uma
  coluna DATE (coluna <op> 'literal' ou 'literal' <op> coluna), valida a data e a
  reescreve no formato canônico 'AAAA-MM-DD' (aceita também 'DD/MM/AAAA').
  Retorna 1 se tudo for válido, 0 se algum literal não for uma data válida.
*/
int normalizaDatasWhere(Lista *tok, tp_table *esquema, int qtdColunas);
