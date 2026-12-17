{
------------------------------------------------------------------------
  Modulo    : TIPOS
  Descricao : Definicao de tipos e variaveis globais
------------------------------------------------------------------------
}

unit tipos;

interface

const
   FF            = #12;
   DELIM_PREF    = '-';
   PREF_COND     = 'S';
   PREF_CONECT   = 'CNT';
   PREF_ITER     = 'I';
   MAX_TAM_SEQ   = 2;
   STR_NULA      = '';
   PONTO         = '.';
   BRANCO        = ' ';
   ASTERISCO     = '*';
   ABRE_LISTA    = '(';
   FECHA_LISTA   = ')';
   INDICAT_SUCES = '->';
   TRACO_VERT    = '|';
   TRACO_HORIZ   = '_';
   DELIMIT       = [BRANCO,',',';'];
   MAIUSCULAS    = ['A'..'Z'];
   DIST_DIAG     = 8;
   MAX_TIPO_PROC = 4;
   MAX_COMANDOS  = 31;
   RAMO : array [0..1] of char = ('V','F');
   COMANDOS : array [1..MAX_COMANDOS] of string =
      ('ACCEPT','ADD','AT','CALL','CLOSE','COMPUTE','DELIMITED',
       'DISPLAY','ELSE','END','END-IF','EXIT','GIVING','IF','INTO',
       'MOVE','MULTIPLY','OPEN','PERFORM','READ','SEARCH','SET',
       'START','STOP','STRING','SUBTRACT','TO','UNLOCK','USE','WHEN',
       'WRITE');

type
   t_procedimento = (DECLARACAO, CONDICAO, CONECTOR);
   t_ligacao      = (PRIMARIO, SECUNDARIO);
   t_execucao     = (VERDADEIRO, FALSO, N_A);
   t_chamada      = (RESOLVIDA, PENDENTE);
   t_linha_int    = string [80];
   t_texto        = text;
   t_arquivo      = file;
   t_arquivo_int  = file of t_linha_int;
   t_grafo        = ^t_vertice;
   t_lista_adj    = ^t_elem_adj;
   t_fila         = ^t_elem_fila;
   t_lista_pal    = ^t_elem_pal;
   t_lista_niv    = ^t_elem_niv;
   t_lista_suc    = ^t_elem_suc;
   t_vertice      = record
                       num_sequencial  : integer;
                       prefixo_proced  : string [15];
                       nome_proced     : string [80];
                       tipo_proced     : t_procedimento;
                       seq_tipo_proced : integer;
                       sit_chamada     : t_chamada;
                       ordem_fila      : integer;
                       marca_visit,
                       marca_orden     : boolean;
                       prefixo_renom   : string [15];
                       linha_inicial,
                       linha_final     : longint;
                       pont_desc       : t_lista_adj;
                       prox_proced     : t_grafo;
                    end;
   t_elem_adj     = record
                       prefixo_iter    : string [15];
                       iteracao        : string [80];
                       pont_proced     : t_grafo;
                       tipo_ligacao    : t_ligacao;
                       cond_execucao   : t_execucao;
                       prox_elem_adj   : t_lista_adj;
                    end;
   t_elem_fila    = record
                       seq_fila        : integer;
                       pont_proced     : t_grafo;
                       prox_elem_fila  : t_fila;
                    end;
   t_elem_pal     = record
                       palavra         : string [80];
                       prox_palav      : t_lista_pal;
                    end;
   t_elem_niv     = record
                       nivel,
                       pos_horiz       : integer;
                       pont_proced     : t_grafo;
                       pont_desc       : t_lista_suc;
                       prox_elem_niv,
                       prox_nivel      : t_lista_niv;
                    end;
   t_elem_suc     = record
                       pont_nivel      : t_lista_niv;
                       pont_adj        : t_lista_adj;
                       prox_elem_suc   : t_lista_suc;
                     end;
   t_num_sequenc  = array [0..MAX_TIPO_PROC] of integer;

var
   entrada,
   saida            : text;
   num_sequenc_tipo : t_num_sequenc;
   aloc_vertice     : t_grafo;
   aloc_elem_adj    : t_lista_adj;
   aloc_elem_pal    : t_lista_pal;
   aloc_elem_fila   : t_fila;
   aloc_elem_niv    : t_lista_niv;
   aloc_elem_suc    : t_lista_suc;

implementation
begin
   assign (entrada, '');
   assign (saida, '');
   reset (entrada);
   rewrite (saida);
end.
