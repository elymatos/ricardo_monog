{
------------------------------------------------------------------------
Modulo    : ANALISE
Descricao : Analise do Codigo Fonte e Geracao da Estrutura Logica
------------------------------------------------------------------------
}

unit analise;

interface
uses tipos, suporte, arquivos, estrut;

function  linha_coment (linha_int : t_linha_int) : boolean;

function  linha_proced (linha_int : t_linha_int) : boolean;

function  ident_comando (identificador : string) : boolean;

function  ident_linha (linha_int     : t_linha_int;
                       identificador : string;
                       pos_inicial   : integer) : boolean;

function  ident_lista (lista_ident   : t_lista_pal;
                       identificador : string) : t_lista_pal;

function  linha_comando (linha_int : t_linha_int) : boolean;

procedure separa_ident (linha_int       : t_linha_int;
                        var lista_ident : t_lista_pal;
                        var num_ident   : integer);

procedure atualiza_lin (grafo_estrut : t_grafo;
                        procedimento : string;
                        lin_inicial,
                        lin_final    : longint);

procedure trata_prim_divis (var fonte     : t_texto;
                            var intermed  : t_arquivo_int;
                            var linha_int : t_linha_int;
                            var num_linha : longint);

procedure trata_declaratives (var fonte     : t_texto;
                              var intermed  : t_arquivo_int;
                              var linha_int : t_linha_int;
                              var num_linha : longint);

procedure trata_perform (var fonte        : t_texto;
                         var intermed     : t_arquivo_int;
                         var linha_int    : t_linha_int;
                         var num_linha    : longint;
                         var grafo_estrut,
                             grafo_pend   : t_grafo;
                         var pont_ident   : t_lista_pal;
                         var nome_chamado,
                             cond_iter    : string;
                         nome_chamador    : string;
                         tipo_lig         : t_ligacao;
                         proc_raiz        : boolean);

procedure trata_if  (var fonte        : t_texto;
                     var intermed     : t_arquivo_int;
                     var linha_int    : t_linha_int;
                     var num_linha    : longint;
                     var grafo_estrut,
                         grafo_pend   : t_grafo;
                     var pont_ident   : t_lista_pal;
                     var nome_chamado : string;
                     nome_chamador    : string;
                     tipo_lig         : t_ligacao;
                     proc_raiz        : boolean);

procedure trata_proc_raiz (var fonte        : t_texto;
                           var intermed     : t_arquivo_int;
                           var linha_int    : t_linha_int;
                           var num_linha    : longint;
                           var grafo_estrut,
                               grafo_pend   : t_grafo);

procedure trata_procedimentos (var fonte        : t_texto;
                               var intermed     : t_arquivo_int;
                               var linha_int    : t_linha_int;
                               var num_linha    : longint;
                               var grafo_estrut,
                                   grafo_pend   : t_grafo);

procedure processa_fonte (var fonte        : t_texto;
                          var intermed     : t_arquivo_int;
                          var grafo_estrut : t_grafo);

implementation
{
------------------------------------------------------------------------
}
function  linha_coment (linha_int : t_linha_int) : boolean;
{
Descricao   : Verifica se uma linha de um arquivo intermediario
              e' um comentario
Parametros  : linha_int - linha do arquivo intermediario
Retorno     : TRUE  - se a linha e' um comentario
              FALSE - caso contrario
Observacoes : -
}
begin
   linha_coment := (copy (linha_int, 7, 1) = ASTERISCO);
end; {linha_coment}
{
------------------------------------------------------------------------
}
function  linha_proced (linha_int : t_linha_int) : boolean;
{
Descricao   : Verifica se uma linha de um arquivo intermediario e'
              declaracao de procedimento
Parametros  : linha_int - linha do arquivo intermediario
Retorno     : TRUE  - se a linha e' um nome de procedimento
              FALSE - caso contrario
Observacoes : -
}
begin
   linha_proced := ((copy (linha_int, 7, 1) <> ASTERISCO) and
                   ((copy (linha_int, 8, 1) <> BRANCO) or
                    (pos ('SECTION.', linha_int) > 0)) and
                   (pos (' DIVISION', linha_int) = 0));
end; {linha_proced}
{
------------------------------------------------------------------------
}
function  ident_comando (identificador : string) : boolean;
{
Descricao   : Verifica se um identificador e' um comando
Parametros  : identificador - identificador a ser reconhecido
Retorno     : TRUE  - se o identificador e' um comando
              FALSE - caso contrario
Observacoes : -
}
var
   ind1,
   ind2,
   ind3      : integer;
   ident_enc : boolean;

begin
   ident_enc := FALSE;
   ind1 := 1;
   ind2 := MAX_COMANDOS;
   while (ind1 <= ind2) and (not (ident_enc)) do begin
      ind3 := (ind1 + ind2) div 2;
      if (COMANDOS [ind3] < identificador) then begin
         ind1 := ind3 + 1;
         end
      else begin
         if (COMANDOS [ind3] > identificador) then begin
            ind2 := ind3 - 1;
            end
         else begin
            ident_enc := TRUE;
         end; {if}
      end; {if}
   end; {while}
   ident_comando := ident_enc;
end; {ident_comando}
{
------------------------------------------------------------------------
}
function  ident_linha (linha_int    : t_linha_int;
                      identificador : string;
                      pos_inicial   : integer) : boolean;
{
Descricao   : Verifica se uma linha de um arquivo intermediario contem
              um identificador
Parametros  : linha_int - linha do arquivo intermediario
              identificador - identificador a ser reconhecido
              pos_inicial - posicao inicial do identificador na linha do
                            arquivo intermediario
Retorno     : TRUE  - se o identificador esta' presente a partir da
                      posicao inicial
              FALSE - caso contrario
Observacoes : -
}
begin
   ident_linha := (copy (linha_int, pos_inicial,
                         length (identificador)) = identificador);
end; {ident_linha}
{
------------------------------------------------------------------------
}
function  ident_lista (lista_ident : t_lista_pal;
                      identificador : string) : t_lista_pal;
{
Descricao   : Verifica se uma lista contem um identificador
Parametros  : lista_ident - lista de identificadores
              identificador - identificador a ser reconhecido
Retorno     : posicao do identificador - se o identificador esta'
                                         presente na lista
              NIL - caso contrario
Observacoes : -
}
var
   ident_enc  : boolean;
   pont_lista : t_lista_pal;

begin
   ident_enc  := FALSE;
   pont_lista := lista_ident;
   while (pont_lista <> NIL) and (not (ident_enc)) do begin
      ident_enc := (pont_lista^.palavra = identificador);
      if (not (ident_enc)) then begin
         pont_lista := pont_lista^.prox_palav;
      end; {if}
   end; {while}
   if (ident_enc) then begin
      ident_lista := pont_lista;
      end
   else begin
      ident_lista := NIL;
   end; {if}
end; {ident_lista}
{
------------------------------------------------------------------------
}
procedure separa_ident (linha_int       : t_linha_int;
                        var lista_ident : t_lista_pal;
                        var num_ident   : integer);
{
Descricao   : Separa os identificadores de uma linha de um arquivo
              fonte
Parametros  : linha_int - linha do arquivo fonte
              lista_ident - lista de identificadores da linha
              num_ident - numero de identificadores da linha
Retorno     : -
Observacoes : -
}
var
   ind1         : integer;
   pos_insercao : t_lista_pal;

begin
   lista_ident := NIL;
   delete (linha_int, 1, 7);
   for ind1 := 1 to length (linha_int) do begin
      if (linha_int [ind1] in DELIMIT) then begin
         linha_int [ind1] := BRANCO;
      end; {if}
   end; {for}
   num_ident := 0;
   while (length (linha_int) <> 0) do begin
      ind1 := 1;
      while (linha_int [ind1] = BRANCO) do begin
         inc (ind1);
      end; {while}
      delete (linha_int, 1, (ind1 - 1));
      if (length (linha_int) > 0) then begin
         ind1 := pos (BRANCO, linha_int);
         new (aloc_elem_pal);
         inc (num_ident);
         if (ind1 > 0) then begin
            aloc_elem_pal^.palavra := copy (linha_int, 1, (ind1 - 1));
            delete (linha_int, 1, ind1);
            end
         else begin
            aloc_elem_pal^.palavra := linha_int;
            linha_int := STR_NULA;
         end; {if}
         aloc_elem_pal^.prox_palav := NIL;
         if (lista_ident = NIL) then begin
            lista_ident  := aloc_elem_pal;
            pos_insercao := aloc_elem_pal;
            end
         else begin
            pos_insercao^.prox_palav := aloc_elem_pal;
            pos_insercao := aloc_elem_pal;
         end;
      end; {if}
   end; {while}
end; {separa_ident}
{
------------------------------------------------------------------------
}
procedure atualiza_lin (grafo_estrut : t_grafo;
                        procedimento : string;
                        lin_inicial,
                        lin_final    : longint);
{
Descricao   : Atualiza as linhas inicial e final de uma declaracao de
              procedimento no arquivo intermediario
Parametros  : grafo_estrut - grafo de estrutura logica
              procedimento - nome do procedimento
              lin_inicial - linha inicial no arquivo intermediario
              lin_final - linha final no arquivo intermediario
Retorno     : -
Observacoes : -
}
var
   prefixo_proc,
   nome_proc    : string;
   proced_pres  : boolean;
   pos_insercao : t_grafo;

begin
   separa_pref (procedimento, DECLARACAO, prefixo_proc, nome_proc);
   proced_pres := busca_proced (grafo_estrut, prefixo_proc,
                                nome_proc, DECLARACAO, pos_insercao);
   if (proced_pres) then begin
      pos_insercao^.linha_inicial := lin_inicial;
      pos_insercao^.linha_final   := lin_final;
   end; {if}
end; {atualiza_lin}
{
------------------------------------------------------------------------
}
function  linha_comando (linha_int : t_linha_int) : boolean;
{
Descricao   : Verifica se uma linha de um arquivo intermediario e'
              linha de comando
Parametros  : linha_int - linha do arquivo intermediario
Retorno     : TRUE  - se a linha e' uma linha de comando
              FALSE - caso contrario
Observacoes : -
}
var
   num_ident   : integer;
   lista_ident : t_lista_pal;

begin
   if (pos (PONTO, linha_int) > 0) then begin
      linha_comando := TRUE;
      end
   else begin
      separa_ident (linha_int, lista_ident, num_ident);
      if (num_ident > 0) then begin
         linha_comando := ident_comando (lista_ident^.palavra);
         end
      else begin
         linha_comando := FALSE;
      end; {if}
   end; {if}
end; {linha_comando}
{
------------------------------------------------------------------------
}
procedure trata_prim_divis (var fonte     : t_texto;
                            var intermed  : t_arquivo_int;
                            var linha_int : t_linha_int;
                            var num_linha : longint);
{
Descricao   : Efetua o tratamento das tres primeiras divisoes de
              um arquivo fonte
Parametros  : fonte - identificador do arquivo fonte
              intermed - identificador do arquivo intermediario
              linha_int - ultima linha lida do arquivo fonte
              num_linha - numero da linha do arquivo intermediario
Retorno     : -
Observacoes : -
}
var
   linha_fonte  : string;
   proc_div_enc : boolean;

begin
   proc_div_enc  := FALSE;
{
   Le o arquivo fonte ate' encontrar PROCEDURE DIVISION
}
   while (not (eof (fonte) or proc_div_enc)) do begin
      le_linha_txt (fonte, linha_fonte);
      linha_int := linha_fonte;
      grava_linha_int (intermed, linha_int, num_linha);
      proc_div_enc := ident_linha (linha_int, 'PROCEDURE', 8);
   end; {while}
end; {trata_prim_div}
{
------------------------------------------------------------------------
}
procedure trata_declaratives (var fonte     : t_texto;
                              var intermed  : t_arquivo_int;
                              var linha_int : t_linha_int;
                              var num_linha : longint);
{
Descricao   : Efetua o tratamento da DECLARATIVES de um arquivo fonte
Parametros  : fonte - identificador do arquivo fonte
              intermed - identificador do arquivo intermediario
              linha_int - ultima linha lida do arquivo fonte
              num_linha - numero da linha do arquivo intermediario
Retorno     : -
Observacoes : -
}
var
   linha_fonte   : string;
   decl_presente,
   end_decl_enc  : boolean;

begin
   end_decl_enc  := FALSE;
   decl_presente := FALSE;
   while (not (eof (fonte) or end_decl_enc)) do begin
   {
      Procura DECLARATIVES ou nome do procedimento raiz
   }
      le_linha_txt (fonte, linha_fonte);
      linha_int := linha_fonte;
      while (not (eof (fonte) or linha_proced (linha_int))) do begin
         grava_linha_int (intermed, linha_int, num_linha);
         le_linha_txt (fonte, linha_fonte);
         linha_int := linha_fonte;
      end; {while}
      if (ident_linha (linha_int, 'DECLARATIVES', 8)) then begin
         decl_presente := TRUE;
         grava_linha_int (intermed, linha_int, num_linha);
      {
         Le o arquivo fonte ate' encontrar END DECLARATIVES
      }
         while (not (eof (fonte) or end_decl_enc)) do begin
            le_linha_txt (fonte, linha_fonte);
            linha_int := linha_fonte;
            grava_linha_int (intermed, linha_int, num_linha);
            end_decl_enc := ident_linha (linha_int, 'END ', 8);
         end; {while}
         le_linha_txt (fonte, linha_fonte);
         linha_int := linha_fonte;
         while (not (eof (fonte) or linha_proced (linha_int)))
            do begin
            grava_linha_int (intermed, linha_int, num_linha);
            le_linha_txt (fonte, linha_fonte);
            linha_int := linha_fonte;
         end; {while}
         end
      else begin
         end_decl_enc := TRUE;
      end; {if}
   end; {while}
{
   Se existe DECLARATIVES, ignora o primeiro procedimento
}
   if (decl_presente) then begin
      grava_linha_int (intermed, linha_int, num_linha);
      le_linha_txt (fonte, linha_fonte);
      linha_int := linha_fonte;
      while (not (eof (fonte) or linha_proced (linha_int))) do begin
         grava_linha_int (intermed, linha_int, num_linha);
         le_linha_txt (fonte, linha_fonte);
         linha_int := linha_fonte;
      end; {while}
   end; {if}
end; {trata_declaratives}
{
------------------------------------------------------------------------
}
procedure trata_perform (var fonte        : t_texto;
                         var intermed     : t_arquivo_int;
                         var linha_int    : t_linha_int;
                         var num_linha    : longint;
                         var grafo_estrut,
                             grafo_pend   : t_grafo;
                         var pont_ident   : t_lista_pal;
                         var nome_chamado,
                             cond_iter    : string;
                         nome_chamador    : string;
                         tipo_lig         : t_ligacao;
                         proc_raiz        : boolean);
{
Descricao   : Efetua o tratamento do comando PERFORM
Parametros  : fonte - identificador do arquivo fonte
              intermed - identificador do arquivo intermediario
              linha_int - ultima linha lida do arquivo fonte
              num_linha - numero da linha do arquivo intermediario
              grafo_estrut - grafo de estrutura logica
              grafo_pend - grafo de pendencias
              pont_ident - lista de identificadores
              nome_chamado - nome do procedimento chamado
              cond_iter - condicao de iteracao
              nome_chamador - nome do procedimento chamador
              tipo_lig - tipo de ligacao com o procedimento chamador
              proc_raiz - tipo de procedimento (raiz = TRUE)
Retorno     : -
Observacoes : -
}
var
   linha_fonte,
   prefixo_proc,
   nome_proc,
   prefixo_conect,
   nome_conect    : string;
   proced_pres    : boolean;
   num_ident      : integer;
   pos_insercao,
   pos_chamador   : t_grafo;
   lista_ident,
   lista_chamada  : t_lista_pal;

begin
   nome_chamado := pont_ident^.prox_palav^.palavra;
   if (proc_raiz) then begin
      insere_proced (grafo_estrut, nome_chamado, DECLARACAO, RESOLVIDA);
   end; {if}
   lista_chamada := pont_ident;
   le_linha_txt (fonte, linha_fonte);
   linha_int := linha_fonte;
   while (not (eof (fonte) or linha_proced (linha_int) or
               linha_comando (linha_int))) do begin
      grava_linha_int (intermed, linha_int, num_linha);
      if (not (linha_coment (linha_int))) then begin
         separa_ident (linha_int, lista_ident, num_ident);
         if (num_ident > 0) then begin
            concat_lista (lista_chamada, lista_ident);
         end; {if}
      end; {if}
      le_linha_txt (fonte, linha_fonte);
      linha_int := linha_fonte;
   end; {while}
   pont_ident := ident_lista (lista_chamada, 'UNTIL');
   if (pont_ident = NIL) then begin
      pont_ident := ident_lista (lista_chamada, 'VARYING');
   end; {if}
   if (pont_ident <> NIL) then begin
      copia_ident (pont_ident, cond_iter);
      end
   else begin
      cond_iter := STR_NULA;
   end; {if}
   if (proc_raiz) then begin
      insere_chamada (grafo_estrut, nome_chamador, DECLARACAO,
                      nome_chamado, DECLARACAO, tipo_lig, N_A,
                      cond_iter);
      end
   else begin
      separa_pref (nome_chamado, DECLARACAO, prefixo_proc, nome_proc);
      proced_pres := busca_proced (grafo_estrut, prefixo_proc,
                                   nome_proc, DECLARACAO, pos_insercao);
      if (proced_pres) then begin
         if (pos_insercao^.sit_chamada = PENDENTE) then begin
            insere_chamada (grafo_estrut, nome_chamador, DECLARACAO,
                            nome_chamado, DECLARACAO, tipo_lig, N_A,
                            cond_iter);
            end
         else begin
            inc (num_sequenc_tipo [succ (ord (CONECTOR))]);
            prefixo_conect := PREF_CONECT +
               int_str (num_sequenc_tipo [succ (ord (CONECTOR))],
                        MAX_TAM_SEQ) + DELIM_PREF;
            nome_conect := prefixo_conect + nome_chamado;
            separa_pref (nome_conect, CONECTOR, prefixo_proc,
                         nome_proc);
            proced_pres := busca_proced (grafo_estrut, prefixo_proc,
                                         nome_proc, CONECTOR,
                                         pos_insercao);
            if (not (proced_pres)) then begin
               insere_proced (grafo_estrut, nome_conect, CONECTOR,
                              RESOLVIDA);
               insere_chamada (grafo_estrut, nome_conect, CONECTOR,
                               nome_chamado, DECLARACAO, PRIMARIO, N_A,
                               STR_NULA);
               separa_pref (nome_chamado, DECLARACAO, prefixo_proc,
                            nome_proc);
               proced_pres := busca_grafo (grafo_estrut, prefixo_proc,
                                           nome_proc, DECLARACAO,
                                           pos_insercao, pos_chamador);
               while (pos_chamador <> NIL) do begin
                  if (proced_pres) then begin
                     separa_pref (nome_conect, CONECTOR, prefixo_proc,
                                  nome_proc);
                     proced_pres :=
                        busca_proced (grafo_estrut, prefixo_proc,
                                      nome_proc, CONECTOR,
                                      pos_insercao);
                     if (proced_pres) then begin
                        subst_chamada (grafo_estrut, pos_chamador,
                                       pos_insercao, nome_chamado);
                     end; {if}
                  end; {if}
                  separa_pref (nome_chamado, DECLARACAO,
                               prefixo_proc, nome_proc);
                  proced_pres :=
                     busca_grafo (grafo_estrut, prefixo_proc,
                                  nome_proc, DECLARACAO,
                                  pos_insercao, pos_chamador);
               end; {while}
            end; {if}
            insere_chamada (grafo_estrut, nome_chamador, DECLARACAO,
                            nome_conect, CONECTOR, tipo_lig, N_A,
                            cond_iter);
         end; {if}
         end
      else begin
         proced_pres := busca_proced (grafo_pend, prefixo_proc,
                                      nome_proc, DECLARACAO,
                                      pos_insercao);
         if (proced_pres) then begin
            liga_proced (grafo_estrut, pos_insercao, nome_chamado,
                         DECLARACAO);
            end
         else begin
            insere_proced (grafo_estrut, nome_chamado, DECLARACAO,
                           PENDENTE);
         end; {if}
         insere_chamada (grafo_estrut, nome_chamador, DECLARACAO,
                         nome_chamado, DECLARACAO, tipo_lig, N_A,
                         cond_iter);
      end; {if}
   end; {if}
end; {trata_perform}
{
------------------------------------------------------------------------
}
procedure trata_if (var fonte        : t_texto;
                    var intermed     : t_arquivo_int;
                    var linha_int    : t_linha_int;
                    var num_linha    : longint;
                    var grafo_estrut,
                        grafo_pend   : t_grafo;
                    var pont_ident   : t_lista_pal;
                    var nome_chamado : string;
                    nome_chamador    : string;
                    tipo_lig         : t_ligacao;
                    proc_raiz        : boolean);
{
Descricao   : Efetua o tratamento do comando IF
Parametros  : fonte - identificador do arquivo fonte
              intermed - identificador do arquivo intermediario
              linha_int - ultima linha lida do arquivo fonte
              num_linha - numero da linha do arquivo intermediario
              grafo_estrut - grafo de estrutura logica
              grafo_pend - grafo de pendencias
              pont_ident - lista de identificadores
              nome_chamado - nome do procedimento chamado
              nome_chamador - nome do procedimento chamador
              tipo_lig - tipo de ligacao com o procedimento chamador
              proc_raiz - tipo de procedimento (raiz = TRUE)
Retorno     : -
Observacoes : -
}
var
   linha_fonte,
   nome_proced,
   nome_cond,
   nome_intermed,
   nome_conect,
   prefixo_proc,
   nome_proc,
   prefixo_cond,
   cond_iter     : string;
   fim_if_enc,
   else_enc,
   else_seg_enc,
   proced_pres   : boolean;
   nivel_if,
   proc_ramo,
   num_ident     : integer;
   cond_exec     : t_execucao;
   pos_insercao,
   grafo_cond    : t_grafo;
   lista_ident,
   lista_chamada : t_lista_pal;

begin
   proc_ramo     := 0;
   nivel_if      := 2;
   fim_if_enc    := FALSE;
   else_enc      := FALSE;
   else_seg_enc  := FALSE;
   lista_chamada := pont_ident^.prox_palav;
   le_linha_txt (fonte, linha_fonte);
   linha_int := linha_fonte;
   while (not (eof (fonte) or linha_proced (linha_int) or
               linha_comando (linha_int))) do begin
      grava_linha_int (intermed, linha_int, num_linha);
      if (not (linha_coment (linha_int))) then begin
         separa_ident (linha_int, lista_ident, num_ident);
         if (num_ident > 0) then begin
            concat_lista (lista_chamada, lista_ident);
         end; {if}
      end; {if}
      le_linha_txt (fonte, linha_fonte);
      linha_int := linha_fonte;
   end; {while}
   copia_ident (lista_chamada, nome_cond);
   inc (num_sequenc_tipo [succ (ord (CONDICAO))]);
   prefixo_cond := PREF_COND +
                   int_str (num_sequenc_tipo [succ (ord (CONDICAO))],
                   MAX_TAM_SEQ);
   nome_proced  := prefixo_cond + DELIM_PREF + nome_cond;
   nome_chamado := nome_proced;
   cond_iter    := STR_NULA;
   cond_exec    := VERDADEIRO;
   insere_proced (grafo_estrut, nome_proced, CONDICAO, RESOLVIDA);
   insere_chamada (grafo_estrut, nome_chamador, DECLARACAO,
                   nome_proced, CONDICAO, tipo_lig, N_A, cond_iter);
   while (not (eof (fonte) or linha_proced (linha_int))) and
         (nivel_if > 0) do begin
      if (not ((else_seg_enc) and (nivel_if < 2))) then begin
         grava_linha_int (intermed, linha_int, num_linha);
      end; {if}
      if (not (linha_coment (linha_int))) then begin
         separa_ident (linha_int, lista_ident, num_ident);
         if (num_ident > 0) then begin
            pont_ident := ident_lista (lista_ident, PONTO);
            fim_if_enc := (pont_ident <> NIL);
            if (not (fim_if_enc)) then begin
               pont_ident := ident_lista (lista_ident, 'END-IF');
               fim_if_enc := (pont_ident <> NIL);
            end; {if}
            pont_ident := ident_lista (lista_ident, 'ELSE');
            else_enc   := (pont_ident <> NIL);
            if (fim_if_enc or else_enc) then begin
               if (proc_ramo > 1) then begin
                  nome_intermed := prefixo_cond +
                                   RAMO [(ord (cond_exec))] +
                                   DELIM_PREF + nome_cond;
                  cond_iter := STR_NULA;
                  insere_proced (grafo_estrut, nome_intermed, CONDICAO,
                                 RESOLVIDA);
                  copia_cond (grafo_estrut, nome_proced, nome_intermed,
                              cond_exec);
                  insere_chamada (grafo_estrut, nome_proced, CONDICAO,
                                  nome_intermed, CONDICAO, PRIMARIO,
                                  cond_exec, cond_iter);
               end; {if}
               if (fim_if_enc) then begin
                  nivel_if := 0;
                  le_linha_txt (fonte, linha_fonte);
                  linha_int := linha_fonte;
                  end
               else begin
                  if (else_enc) then begin
                     cond_exec := succ (cond_exec);
                     dec (nivel_if);
                     proc_ramo := 0;
                  end; {if}
               end; {if}
            end; {if}
            if (nivel_if > 0) then begin
               pont_ident := ident_lista (lista_ident, 'IF');
               if (pont_ident <> NIL) then begin
                  trata_if (fonte, intermed, linha_int, num_linha,
                            grafo_estrut, grafo_pend, pont_ident,
                            nome_intermed, nome_chamador, SECUNDARIO,
                            proc_raiz);
                  insere_chamada (grafo_estrut, nome_proced,
                                  CONDICAO, nome_intermed,
                                  CONDICAO, PRIMARIO, cond_exec,
                                  cond_iter);
                  inc (proc_ramo);
                  end
               else begin
                  pont_ident := ident_lista (lista_ident, 'PERFORM');
                  if (pont_ident <> NIL) then begin
                     trata_perform (fonte, intermed, linha_int,
                                    num_linha, grafo_estrut,
                                    grafo_pend, pont_ident,
                                    nome_intermed, cond_iter,
                                    nome_chamador, SECUNDARIO,
                                    proc_raiz);
                                    nome_conect := PREF_CONECT +
                 int_str (num_sequenc_tipo [succ (ord (CONECTOR))],
                          MAX_TAM_SEQ) + DELIM_PREF + nome_intermed;
                     separa_pref (nome_conect, CONECTOR, prefixo_proc,
                                  nome_proc);
                     proced_pres :=
                        busca_proced (grafo_estrut, prefixo_proc,
                                      nome_proc, CONECTOR,
                                      pos_insercao);
                     if (proced_pres) then begin
                        insere_chamada (grafo_estrut, nome_proced,
                                        CONDICAO, nome_conect,
                                        CONECTOR, PRIMARIO, cond_exec,
                                        cond_iter);
                        end
                     else begin
                        insere_chamada (grafo_estrut, nome_proced,
                                        CONDICAO, nome_intermed,
                                        DECLARACAO, PRIMARIO, cond_exec,
                                        cond_iter);
                     end; {if}
                     inc (proc_ramo);
                     end
                  else begin
                     le_linha_txt (fonte, linha_fonte);
                     linha_int := linha_fonte;
                  end; {if}
               end; {if}
            end; {if}
            end
         else begin
            le_linha_txt (fonte, linha_fonte);
            linha_int := linha_fonte;
         end; {if}
         end
      else begin
         le_linha_txt (fonte, linha_fonte);
         linha_int := linha_fonte;
      end; {if}
      separa_ident (linha_int, lista_ident, num_ident);
      pont_ident   := ident_lista (lista_ident, 'ELSE');
      else_seg_enc := (pont_ident <> NIL);
   end; {while}
end; {trata_if}
{
------------------------------------------------------------------------
}
procedure trata_proc_raiz (var fonte        : t_texto;
                           var intermed     : t_arquivo_int;
                           var linha_int    : t_linha_int;
                           var num_linha    : longint;
                           var grafo_estrut,
                               grafo_pend   : t_grafo);

{
Descricao   : Efetua o tratamento do procedimento raiz de
              um arquivo fonte
Parametros  : fonte - identificador do arquivo fonte
              intermed - identificador do arquivo intermediario
              linha_int - ultima linha lida do arquivo fonte
              num_linha - numero da linha do arquivo intermediario
              grafo_estrut - grafo de estrutura logica
              grafo_pend - grafo de pendencias
Retorno     : -
Observacoes : -
}
var
   linha_fonte,
   nome_proced,
   nome_chamador,
   cond_iter     : string;
   num_ident     : integer;
   lin_inicial,
   lin_final     : longint;
   pont_ident,
   lista_ident,
   lista_chamada : t_lista_pal;

begin
   lin_inicial := num_linha;
   grava_linha_int (intermed, linha_int, num_linha);
   separa_ident (linha_int, lista_ident, num_ident);
   nome_chamador := lista_ident^.palavra;
   insere_proced (grafo_estrut, nome_chamador, DECLARACAO, RESOLVIDA);
   le_linha_txt (fonte, linha_fonte);
   linha_int := linha_fonte;
   while (not (eof (fonte) or linha_proced (linha_int))) do begin
      grava_linha_int (intermed, linha_int, num_linha);
      if (not (linha_coment (linha_int))) then begin
         separa_ident (linha_int, lista_ident, num_ident);
         if (num_ident > 0) then begin
            pont_ident := ident_lista (lista_ident, 'IF');
            if (pont_ident <> NIL) then begin
               trata_if (fonte, intermed, linha_int, num_linha,
                         grafo_estrut, grafo_pend, pont_ident,
                         nome_proced, nome_chamador, PRIMARIO, TRUE);
               end
            else begin
               pont_ident := ident_lista (lista_ident, 'PERFORM');
               if (pont_ident <> NIL) then begin
                  trata_perform (fonte, intermed, linha_int,
                                 num_linha, grafo_estrut,
                                 grafo_pend, pont_ident, nome_proced,
                                 cond_iter, nome_chamador, PRIMARIO,
                                 TRUE);
                  end
               else begin
                  le_linha_txt (fonte, linha_fonte);
                  linha_int := linha_fonte;
               end; {if}
            end; {if}
            end
         else begin
            le_linha_txt (fonte, linha_fonte);
            linha_int := linha_fonte;
         end; {if}
         end
      else begin
         le_linha_txt (fonte, linha_fonte);
         linha_int := linha_fonte;
      end; {if}
   end; {while}
   lin_final := num_linha - 1;
   atualiza_lin (grafo_estrut, nome_chamador, lin_inicial, lin_final);
end; {trata_proc_raiz}
{
------------------------------------------------------------------------
}
procedure trata_procedimentos (var fonte        : t_texto;
                               var intermed     : t_arquivo_int;
                               var linha_int    : t_linha_int;
                               var num_linha    : longint;
                               var grafo_estrut,
                                   grafo_pend   : t_grafo);

{
Descricao   : Efetua o tratamento dos procedimentos de um arquivo fonte
Parametros  : fonte - identificador do arquivo fonte
              intermed - identificador do arquivo intermediario
              linha_int - ultima linha lida do arquivo fonte
              num_linha - numero da linha do arquivo intermediario
              grafo_estrut - grafo de estrutura logica
              grafo_pend - grafo de pendencias
Retorno     : -
Observacoes : -
}
var
   linha_fonte,
   nome_chamador,
   prefixo_proc,
   nome_proc,
   nome_proced,
   cond_iter     : string;
   proced_pres   : boolean;
   num_ident     : integer;
   lin_inicial,
   lin_final     : longint;
   grafo_alt,
   pos_insercao  : t_grafo;
   pont_ident,
   lista_ident,
   lista_chamada : t_lista_pal;

begin
   lin_inicial := num_linha;
   grafo_alt   := grafo_estrut;
   grava_linha_int (intermed, linha_int, num_linha);
   separa_ident (linha_int, lista_ident, num_ident);
   nome_chamador := lista_ident^.palavra;
   separa_pref (nome_chamador, DECLARACAO, prefixo_proc, nome_proc);
   proced_pres := busca_proced (grafo_estrut, prefixo_proc, nome_proc,
                               DECLARACAO, pos_insercao);
   if (not (proced_pres)) then begin
      proced_pres := busca_proced (grafo_pend, prefixo_proc,
                                   nome_proc, DECLARACAO, pos_insercao);
      if (not (proced_pres)) then begin
         insere_proced (grafo_pend, nome_chamador, DECLARACAO,
                        PENDENTE);
         grafo_alt := grafo_pend;
      end; {if}
   end; {if}
   le_linha_txt (fonte, linha_fonte);
   linha_int := linha_fonte;
   while (not (eof (fonte) or linha_proced (linha_int))) do begin
      grava_linha_int (intermed, linha_int, num_linha);
      if (not (linha_coment (linha_int))) then begin
         separa_ident (linha_int, lista_ident, num_ident);
         if (num_ident > 0) then begin
            pont_ident := ident_lista (lista_ident, 'IF');
            if (pont_ident <> NIL) then begin
               trata_if (fonte, intermed, linha_int, num_linha,
                         grafo_alt, grafo_pend, pont_ident,
                         nome_proced, nome_chamador, PRIMARIO, FALSE);
               end
            else begin
               pont_ident := ident_lista (lista_ident, 'PERFORM');
               if (pont_ident <> NIL) then begin
                  trata_perform (fonte, intermed, linha_int,
                                 num_linha, grafo_alt, grafo_pend,
                                 pont_ident, nome_proced, cond_iter,
                                 nome_chamador, PRIMARIO, FALSE);
                  end
               else begin
                  le_linha_txt (fonte, linha_fonte);
                  linha_int := linha_fonte;
               end; {if}
            end; {if}
            end
         else begin
            le_linha_txt (fonte, linha_fonte);
            linha_int := linha_fonte;
         end; {if}
         end
      else begin
         le_linha_txt (fonte, linha_fonte);
         linha_int := linha_fonte;
      end; {if}
   end; {while}
   if (eof (fonte)) then begin
      grava_linha_int (intermed, linha_int, num_linha);
   end; {if}
   lin_final := num_linha - 1;
   atualiza_lin (grafo_alt, nome_chamador, lin_inicial, lin_final);
end; {trata_procedimentos}
{
------------------------------------------------------------------------
}
procedure processa_fonte (var fonte        : t_texto;
                          var intermed     : t_arquivo_int;
                          var grafo_estrut : t_grafo);
{
Descricao   : Processa um arquivo fonte
Parametros  : fonte - identificador do arquivo fonte
              intermed - identificador do arquivo intermediario
              grafo_estrut - grafo de estrutura logica
Retorno     : -
Observacoes : -
}
var
   linha_fonte : string;
   linha_int   : t_linha_int;
   num_linha   : longint;
   grafo_pend  : t_grafo;

begin
   num_linha  := 1;
   cria_grafo (grafo_estrut);
   cria_grafo (grafo_pend);
{
   Trata as tres primeiras divisioes
}
   trata_prim_divis (fonte, intermed, linha_int, num_linha);
{
   Trata DECLARATIVES
}
   trata_declaratives (fonte, intermed, linha_int, num_linha);
{
   Trata procedimentos
}
   trata_proc_raiz (fonte, intermed, linha_int, num_linha,
                    grafo_estrut, grafo_pend);
   while (not (eof (fonte))) do begin
      trata_procedimentos (fonte, intermed, linha_int, num_linha,
                           grafo_estrut, grafo_pend);
   end; {while}
end; {processa_fonte}
{
------------------------------------------------------------------------
}
begin
end.
