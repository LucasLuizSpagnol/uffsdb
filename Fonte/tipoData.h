#pragma once

/* ----------------------------------------------------------------------------------------------
    TIPO DATE (DATA) DO UFFSDB

    Letra do tipo no esquema (fs_schema.dat): 'T'
    ('D' já é usado pelo tipo DOUBLE).

    Armazenamento: inteiro de 4 bytes no formato AAAAMMDD.
        Ex.: 2024-03-15  ->  20240315

    Formatos aceitos na entrada (INSERT, UPDATE e WHERE):
        'AAAA-MM-DD'  (ISO, formato canônico interno)
        'DD/MM/AAAA'  (formato brasileiro)

    Formatos de exibição (SELECT), escolhidos com o comando:
        SET DATESTYLE ISO;   ->  2024-03-15   (padrão)
        SET DATESTYLE BR;    ->  15/03/2024
   ---------------------------------------------------------------------------------------------*/

#define TIPO_DATA 'T'

#define TAMANHO_TEXTO_DATA 11 // "AAAA-MM-DD" + '\0'

#define ESTILO_DATA_ISO 0
#define ESTILO_DATA_BR 1

/* Converte um texto ('AAAA-MM-DD' ou 'DD/MM/AAAA', com ou sem aspas simples) para o inteiro
 * AAAAMMDD. Valida mês (1-12), dia (de acordo com o mês e ano bissexto) e ano (1-9999).
 * Retorna 1 se a data é válida (e preenche *saida) ou 0 caso contrário. */
int textoParaData(const char *texto, int *saida);

/* Formata o inteiro AAAAMMDD como texto no estilo pedido (ESTILO_DATA_ISO ou ESTILO_DATA_BR).
 * saida deve ter pelo menos TAMANHO_TEXTO_DATA bytes. */
void dataParaTexto(int data, char *saida, int estilo);

/* Formata a data no estilo de exibição atual da sessão (definido por SET DATESTYLE). */
void dataParaTextoExibicao(int data, char *saida);

/* Normaliza um texto de data para o formato canônico 'AAAA-MM-DD' (sem aspas).
 * saida deve ter pelo menos TAMANHO_TEXTO_DATA bytes. Retorna 1 se válido, 0 caso contrário. */
int normalizaTextoData(const char *texto, char *saida);

/* Define o estilo de exibição de datas a partir de um nome ("ISO" ou "BR", sem diferenciar
 * maiúsculas e minúsculas). Retorna 1 se o estilo é válido, 0 caso contrário. */
int defineEstiloData(const char *nome);

/* Retorna o estilo de exibição de datas atual. */
int estiloDataAtual();
