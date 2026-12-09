#include <stdio.h>
#include <string.h>
#include <strings.h>
#include <ctype.h>

#include "tipoData.h"

// Estilo de exibição das datas na sessão atual (alterado por SET DATESTYLE).
static int estiloExibicao = ESTILO_DATA_ISO;

static int ehBissexto(int ano)
{
    return (ano % 4 == 0 && ano % 100 != 0) || (ano % 400 == 0);
}

static int diasNoMes(int mes, int ano)
{
    static const int dias[] = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};
    if (mes == 2 && ehBissexto(ano))
        return 29;
    return dias[mes - 1];
}

// Lê exatamente n dígitos a partir de s. Retorna -1 se algum caractere não for dígito.
static int leDigitos(const char *s, int n)
{
    int valor = 0;
    for (int i = 0; i < n; i++)
    {
        if (!isdigit((unsigned char)s[i]))
            return -1;
        valor = valor * 10 + (s[i] - '0');
    }
    return valor;
}

int textoParaData(const char *texto, int *saida)
{
    if (texto == NULL)
        return 0;

    // Remove aspas simples, caso o texto venha do lexer ('2024-01-01').
    char buf[TAMANHO_TEXTO_DATA];
    size_t len = strlen(texto);
    if (len >= 2 && texto[0] == '\'' && texto[len - 1] == '\'')
    {
        texto++;
        len -= 2;
    }
    if (len != 10)
        return 0;
    memcpy(buf, texto, 10);
    buf[10] = '\0';

    int ano, mes, dia;
    if (buf[4] == '-' && buf[7] == '-')
    { // AAAA-MM-DD
        ano = leDigitos(buf, 4);
        mes = leDigitos(buf + 5, 2);
        dia = leDigitos(buf + 8, 2);
    }
    else if (buf[2] == '/' && buf[5] == '/')
    { // DD/MM/AAAA
        dia = leDigitos(buf, 2);
        mes = leDigitos(buf + 3, 2);
        ano = leDigitos(buf + 6, 4);
    }
    else
        return 0;

    if (ano < 1 || mes < 1 || mes > 12 || dia < 1)
        return 0;
    if (dia > diasNoMes(mes, ano))
        return 0;

    *saida = ano * 10000 + mes * 100 + dia;
    return 1;
}

void dataParaTexto(int data, char *saida, int estilo)
{
    int ano = data / 10000;
    int mes = (data / 100) % 100;
    int dia = data % 100;

    // buffer maior que o necessário: o compilador não sabe que o ano tem no máximo 4 dígitos
    char temp[32];
    if (estilo == ESTILO_DATA_BR)
        snprintf(temp, sizeof(temp), "%02d/%02d/%04d", dia, mes, ano);
    else
        snprintf(temp, sizeof(temp), "%04d-%02d-%02d", ano, mes, dia);

    strncpy(saida, temp, TAMANHO_TEXTO_DATA - 1);
    saida[TAMANHO_TEXTO_DATA - 1] = '\0';
}

void dataParaTextoExibicao(int data, char *saida)
{
    dataParaTexto(data, saida, estiloExibicao);
}

int normalizaTextoData(const char *texto, char *saida)
{
    int data;
    if (!textoParaData(texto, &data))
        return 0;
    dataParaTexto(data, saida, ESTILO_DATA_ISO);
    return 1;
}

int defineEstiloData(const char *nome)
{
    if (strcasecmp(nome, "ISO") == 0)
        estiloExibicao = ESTILO_DATA_ISO;
    else if (strcasecmp(nome, "BR") == 0)
        estiloExibicao = ESTILO_DATA_BR;
    else
        return 0;
    return 1;
}

int estiloDataAtual()
{
    return estiloExibicao;
}
