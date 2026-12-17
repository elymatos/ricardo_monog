{
------------------------------------------------------------------------
Modulo    : ESTRUT
Descricao : Rotinas de Gerenciamento de Estruturas de Dados
------------------------------------------------------------------------
}

unit estrut;

interface
uses tipos, suporte;

procedure copia_ident (lista_ident       : t_lista_pal;
                       var identificador : string);

procedure concat_lista (var lista_dest : t_lista_pal;
                        lista_orig     : t_lista_pal);

procedure copia_nivel (grafo_estrut    : t_grafo;
                       lista_nivel     : t_lista_niv;
                       var arvore_diag : t_lista_niv);

procedure separa_pref (procedimento     : string;
                       tipo_proc        : t_procedimento;
                       var prefixo_proc,
                           nome_proc    : string);

procedure cria_grafo (var grafo_estrut : t_grafo);

procedure desmarca_grafo (grafo_estrut : t_grafo);

procedure copia_cond (grafo_estrut   : t_grafo;
                      cond_chamadora,
                      cond_chamada   : string;
                      cond_exec      : t_execucao);

procedure cria_fila (var frente_fila,
                         fim_fila : t_fila);

procedure insere_fila (var frente_fila,
                           fim_fila    : t_fila;
                       pont_proc       : t_grafo);

procedure retira_fila (var frente_fila,
                           fim_fila    : t_fila;
                       pont_proc       : t_grafo);

function  busca_grafo (grafo_estrut     : t_grafo;
                       prefixo_proc,
                       nome_proc        : string;
                       tipo_proc        : t_procedimento;
                       var pos_insercao,
                           pos_chamador : t_grafo) : boolean;

function  busca_proced (grafo_estrut     : t_grafo;
                        prefixo_proc,
                        nome_proc        : string;
                        tipo_proc        : t_procedimento;
                        var pos_insercao : t_grafo) : boolean;

procedure insere_proced (var grafo_estrut : t_grafo;
                         procedimento     : string;
                         tipo_proc        : t_procedimento;
                         situacao_cham    : t_chamada);

procedure liga_proced (var grafo_estrut : t_grafo;
                       pont_proced      : t_grafo;
                       procedimento     : string;
                       tipo_proc        : t_procedimento);

procedure insere_chamada (var grafo_estrut : t_grafo;
                          proc_chamador    : string;
                          tipo_chamador    : t_procedimento;
                          proc_chamado     : string;
                          tipo_chamado     : t_procedimento;
                          tipo_lig         : t_ligacao;
                          cond_exec        : t_execucao;
                          cond_iter        : string);

procedure subst_chamada (var grafo_estrut : t_grafo;
                         pont_chamador,
                         pont_conect      : t_grafo;
                         proc_chamado     : string);

implementation
{
------------------------------------------------------------------------
}
procedure copia_ident (lista_ident       : t_lista_pal;
                       var identificador : string);
{
Descricao   : Copia o conteudo de uma lista para um identificador
Parametros  : lista_ident - lista a ser copiada
              identificador - identificador a ser alterado
Retorno     : -
Observacoes : -
}
var
   pont_ident : t_lista_pal;

begin
   identificador := STR_NULA;
   pont_ident    := lista_ident;
   while (pont_ident <> NIL) do begin
      identificador := concat (identificador, pont_ident^.palavra,
                               BRANCO);
      pont_ident    := pont_ident^.prox_palav;
   end; {while}
   delete (identificador, length (identificador), 1);
end; {copia_ident}
{
------------------------------------------------------------------------
}
procedure concat_lista (var lista_dest : t_lista_pal;
                        lista_orig     : t_lista_pal);
{
Descricao   : Concatena duas listas
Parametros  : lista_dest - lista a ser alterada
              lista_orig - lista a ser concatenada
Retorno     : -
Observacoes : -
}
var
   pont_ident,
   pos_insercao : t_lista_pal;

begin
   if (lista_orig <> NIL) then begin
      if (lista_dest = NIL) then begin
         lista_dest := lista_orig;
         end
      else begin
         pont_ident := lista_dest;
         while (pont_ident <> NIL) do begin
            pos_insercao := pont_ident;
            pont_ident   := pont_ident^.prox_palav;
         end; {while}
         pos_insercao^.prox_palav := lista_orig;
      end; {if}
   end; {if}
end; {concat_lista}
{
------------------------------------------------------------------------
}
procedure copia_nivel (grafo_estrut    : t_grafo;
                       lista_nivel     : t_lista_niv;
                       var arvore_diag : t_lista_niv);
{
Descricao   : Efetua uma copia de uma lista de procedimentos por nivel
              para uma arvore de diagrama
Parametros  : grafo_estrut - grafo de estrutura logica
              lista_nivel - lista de procedimentos por nivel
              arvore_diag - arvore de diagrama
Retorno     : -
Observacoes : -
}
var
   proced_enc    : boolean;
   pont_sucess   : t_lista_adj;
   pont_orig,
   pont_lista,
   pont_nivel,
   pos_insercao,
   pont_insercao,
   pont_conect,
   lista_conect  : t_lista_niv;

begin
   arvore_diag  := NIL;
   lista_conect := NIL;
   pont_orig    := lista_nivel;
   while (pont_orig <> NIL) do begin
      pont_lista  := NIL;
      pont_conect := NIL;
      pont_nivel  := pont_orig^.prox_elem_niv;
      while (pont_nivel <> NIL) do begin
         new (aloc_elem_niv);
         with aloc_elem_niv^ do begin
            nivel         := pont_nivel^.nivel;
            pos_horiz     := 0;
            pont_proced   := pont_nivel^.pont_proced;
            pont_desc     := pont_nivel^.pont_desc;
            prox_elem_niv := NIL;
            prox_nivel    := NIL;
         end; {with}
         aloc_elem_niv^.prox_elem_niv := pont_lista;
         pont_lista  := aloc_elem_niv;
         pont_sucess := pont_nivel^.pont_proced^.pont_desc;
         while (pont_sucess <> NIL) do begin
            if (pont_sucess^.pont_proced^.tipo_proced = CONECTOR) and
               (pont_sucess^.tipo_ligacao = PRIMARIO) then begin
               proced_enc := FALSE;
               if (pont_orig^.prox_nivel <> NIL) then begin
                  pont_insercao := pont_orig^.prox_nivel^.prox_elem_niv;
                  while (pont_insercao <> NIL) and (not (proced_enc))
                     do begin
                     proced_enc :=
                        (pont_insercao^.pont_proced =
                         pont_sucess^.pont_proced);
                     pont_insercao := pont_insercao^.prox_elem_niv;
                  end; {while}
               end; {if}
               if (not (proced_enc)) then begin
                  new (aloc_elem_niv);
                  with aloc_elem_niv^ do begin
                     nivel         := pont_nivel^.nivel;
                     pos_horiz     := 0;
                     pont_proced   := pont_sucess^.pont_proced;
                     pont_desc     := NIL;
                     prox_elem_niv := NIL;
                     prox_nivel    := NIL;
                  end; {with}
                  aloc_elem_niv^.prox_elem_niv := pont_conect;
                  pont_conect := aloc_elem_niv;
               end; {if}
            end; {if}
            pont_sucess := pont_sucess^.prox_elem_adj;
         end; {while}
         pont_nivel := pont_nivel^.prox_elem_niv;
      end; {while}
      if (pont_lista <> NIL) then begin
         pont_insercao := pont_lista;
         while (pont_insercao <> NIL) do begin
            pos_insercao  := pont_insercao;
            pont_insercao := pont_insercao^.prox_elem_niv;
         end; {while}
         pos_insercao^.prox_elem_niv := lista_conect;
      end; {if}
      lista_conect := pont_conect;
      new (aloc_elem_niv);
      with aloc_elem_niv^ do begin
         nivel         := pont_orig^.nivel;
         pos_horiz     := 0;
         pont_proced   := NIL;
         pont_desc     := NIL;
         prox_elem_niv := pont_lista;
         prox_nivel    := NIL;
      end; {with}
      pos_insercao := arvore_diag;
      if (pos_insercao = NIL) then begin
         arvore_diag := aloc_elem_niv;
         end
      else begin
         pont_insercao := pos_insercao;
         while (pont_insercao <> NIL) do begin
            pos_insercao  := pont_insercao;
            pont_insercao := pont_insercao^.prox_nivel;
         end; {while}
         pos_insercao^.prox_nivel := aloc_elem_niv;
      end; {if}
      pont_orig := pont_orig^.prox_nivel;
   end; {while}
end; {copia_nivel}
{
------------------------------------------------------------------------
}
procedure separa_pref (procedimento  : string;
                       tipo_proc     : t_procedimento;
                       var prefixo_proc,
                           nome_proc : string);
{
Descricao   : Separa o prefixo do nome de um procedimento
Parametros  : procedimento - nome completo do procedimento
              prefixo_proc - prefixo do procedimento
              nome_proc - nome do procedimento sem o prefixo
Retorno     : -
Observacoes : -
}
var
   ind1 : integer;

begin
   if (tipo_proc = DECLARACAO) then begin
      if (procedimento [1] in MAIUSCULAS) then begin
         ind1 := 2;
         while (not (procedimento [ind1] in MAIUSCULAS)) do begin
            inc (ind1);
         end; {while}
         prefixo_proc := copy (procedimento, 1, (ind1 - 2));
         if (pos (PONTO, procedimento) > 0) then begin
            nome_proc := copy (procedimento, ind1,
                               (pos (PONTO, procedimento) - ind1));
            end
         else begin
            nome_proc := copy (procedimento, ind1,
                               length (procedimento));
         end; {if}
         end
      else begin
         prefixo_proc := STR_NULA;
         nome_proc := procedimento;
      end; {if}
      end
   else begin
      if (tipo_proc = CONDICAO) or (tipo_proc = CONECTOR) then begin
         ind1         := pos (DELIM_PREF, procedimento);
         prefixo_proc := copy (procedimento, 1, (ind1 - 1));
         delete (procedimento, 1, ind1);
         ind1      := pos (DELIM_PREF, procedimento);
         nome_proc := copy (procedimento, (ind1 + 1),
                            length (procedimento));
      end; {if}
   end; {if}
end; {separa_pref}
{
------------------------------------------------------------------------
}
procedure cria_grafo (var grafo_estrut : t_grafo);
{
Descricao   : Cria o grafo de estrutura logica
Parametros  : grafo_estrut - grafo a ser criado
Retorno     : -
Observacoes : -
}
var
   ind1 : integer;

begin
   grafo_estrut := NIL;
   for ind1:= 0 to MAX_TIPO_PROC do begin
      num_sequenc_tipo [ind1] := 0;
   end; {for}
end; {cria_grafo}
{
------------------------------------------------------------------------
}
procedure desmarca_grafo (grafo_estrut : t_grafo);
{
Descricao   : Desmarca os vertice do grafo de estrutura logica
Parametros  : grafo_estrut - grafo a ser alterado
Retorno     : -
Observacoes : -
}
var
   pont_proced : t_grafo;

begin
   pont_proced := grafo_estrut;
   while (pont_proced <> NIL) do begin
      with pont_proced^ do begin
         ordem_fila  := 0;
         marca_visit := FALSE;
         marca_orden := FALSE;
      end; {with}
      pont_proced := pont_proced^.prox_proced;
   end; {while}
end; {desmarca_grafo}
{
------------------------------------------------------------------------
}
procedure copia_cond (grafo_estrut   : t_grafo;
                      cond_chamadora,
                      cond_chamada   : string;
                      cond_exec      : t_execucao);
{
Descricao   : Copia os sucessores de uma condicao para outra
Parametros  : grafo_estrut - grafo de estrutura logica
              cond_chamadora - condicao origem
              cond_chamada - condicao destino
              cond_exec - condicao de execucao
Retorno     : -
Observacoes : -
}
var
   proced_pres   : boolean;
   prefixo_proc,
   nome_proc     : string;
   pos_chamadora,
   pos_chamada   : t_grafo;

begin
   separa_pref (cond_chamada, CONDICAO, prefixo_proc, nome_proc);
   proced_pres := busca_proced (grafo_estrut, prefixo_proc, nome_proc,
                                CONDICAO, pos_chamada);
   if (proced_pres) then begin
      separa_pref (cond_chamadora, CONDICAO, prefixo_proc, nome_proc);
      proced_pres := busca_proced (grafo_estrut, prefixo_proc,
                                   nome_proc, CONDICAO, pos_chamadora);
      if (proced_pres) then begin
         if (cond_exec = VERDADEIRO) then begin
            pos_chamada^.pont_desc   := pos_chamadora^.pont_desc;
            pos_chamadora^.pont_desc := NIL;
            end
         else begin
            pos_chamada^.pont_desc :=
                pos_chamadora^.pont_desc^.prox_elem_adj;
            pos_chamadora^.pont_desc^.prox_elem_adj := NIL;
         end; {if}
      end; {if}
   end; {if}
end; {copia_cond}
{
------------------------------------------------------------------------
}
procedure cria_fila (var frente_fila,
                         fim_fila    : t_fila);
{
Descricao   : Cria uma fila de procedimentos
Parametros  : frente_fila - posicao inicial da fila
              fim_fila - posicao final da fila
Retorno     : -
Observacoes : -
}
var
   pont_fila : t_fila;

begin
   frente_fila := NIL;
   fim_fila    := NIL;
end; {cria_fila}
{
------------------------------------------------------------------------
}
procedure insere_fila (var frente_fila,
                           fim_fila    : t_fila;
                       pont_proc       : t_grafo);
{
Descricao   : Insere um procedimento em uma fila
Parametros  : frente_fila - posicao inicial da fila
              fim_fila - posicao final da fila
              pont_proc - procedimento a ser inserido
Retorno     : -
Observacoes : -
}
begin
   new (aloc_elem_fila);
   if (fim_fila = NIL) then begin
      frente_fila := aloc_elem_fila;
      fim_fila    := aloc_elem_fila;
      end
   else begin
      fim_fila^.prox_elem_fila := aloc_elem_fila;
      fim_fila := aloc_elem_fila;
   end; {if}
   with aloc_elem_fila^ do begin
      seq_fila       := succ (fim_fila^.seq_fila);
      pont_proced    := pont_proc;
      prox_elem_fila := NIL;
   end; {with}
   pont_proc^.ordem_fila := aloc_elem_fila^.seq_fila;
end; {insere_fila}
{
------------------------------------------------------------------------
}
procedure retira_fila (var frente_fila,
                           fim_fila    : t_fila;
                       pont_proc       : t_grafo);
{
Descricao   : Retira um procedimento de uma fila
Parametros  : frente_fila - posicao inicial da fila
              fim_fila - posicao final da fila
              pont_proc - procedimento a ser retirado
Retorno     : -
Observacoes : -
}
begin
   pont_proc^.ordem_fila := 0;
   frente_fila := frente_fila^.prox_elem_fila;
end; {retira_fila}
{
------------------------------------------------------------------------
}
function  busca_grafo (grafo_estrut     : t_grafo;
                       prefixo_proc,
                       nome_proc        : string;
                       tipo_proc        : t_procedimento;
                       var pos_insercao,
                           pos_chamador : t_grafo) : boolean;
{
Descricao   : Efetua busca em largura no grafo de estrutura logica
Parametros  : grafo_estrut - grafo de estrutura logica
              prefixo_proc - prefixo do procedimento
              nome_proc - nome do procedimento
              tipo_proc - tipo do procedimento a ser verificado
              pos_insercao - posicao do procedimento, caso exista, ou
                             do ultimo procedimento do grafo, caso
                             contrario
              pos_chamador - posicao do procedimento chamador, caso
                             exista
Retorno     : TRUE, caso o procedimento exista
              FALSE, caso contrario
Observacoes : -
}
var
   proced_enc   : boolean;
   pont_proced  : t_grafo;
   pont_descend : t_lista_adj;
   frente_fila,
   fim_fila     : t_fila;

begin
   desmarca_grafo (grafo_estrut);
   cria_fila (frente_fila, fim_fila);
   pos_insercao := NIL;
   pos_chamador := NIL;
   grafo_estrut^.marca_visit := TRUE;
   insere_fila (frente_fila, fim_fila, grafo_estrut);
   proced_enc := FALSE;
   while (frente_fila <> NIL) and (not (proced_enc)) do begin
      pos_insercao := frente_fila^.pont_proced;
      with frente_fila^.pont_proced^ do begin
         pont_descend := pont_desc;
         while (pont_descend <> NIL) and (not (proced_enc)) do begin
            pont_proced := pont_descend^.pont_proced;
            if (pont_proced^.tipo_proced <> CONECTOR) then begin
               if (pont_proced^.prefixo_proced = prefixo_proc) and
                  (pont_proced^.nome_proced = nome_proc)
                  then begin
                  proced_enc   := TRUE;
                  pos_insercao := pont_proced;
                  pos_chamador := frente_fila^.pont_proced;
                  end
               else begin
                  if (not (pont_proced^.marca_visit)) then begin
                     pont_proced^.marca_visit := TRUE;
                     insere_fila (frente_fila, fim_fila, pont_proced);
                  end; {if}
               end; {if}
            end; {if}
            pont_descend := pont_descend^.prox_elem_adj;
         end; {while}
      end; {with}
      retira_fila (frente_fila, fim_fila, frente_fila^.pont_proced);
   end; {while}
   desmarca_grafo (grafo_estrut);
   busca_grafo := proced_enc;
end; {busca_grafo}
{
------------------------------------------------------------------------
}
function  busca_proced (grafo_estrut     : t_grafo;
                        prefixo_proc,
                        nome_proc        : string;
                        tipo_proc        : t_procedimento;
                        var pos_insercao : t_grafo) : boolean;
{
Descricao   : Efetua busca no grafo de estrutura logica para verificar
              a existencia de um procedimento
Parametros  : grafo_estrut - grafo de estrutura logica
              prefixo_proc - prefixo do procedimento
              nome_proc - nome do procedimento
              tipo_proc - tipo do procedimento a ser verificado
              pos_insercao - posicao do procedimento, caso exista, ou
                             do ultimo procedimento do grafo, caso
                             contrario
Retorno     : TRUE, caso o procedimento exista
              FALSE, caso contrario
Observacoes : -
}
var
   proced_enc  : boolean;
   pont_proced : t_grafo;

begin
   proced_enc   := FALSE;
   pos_insercao := NIL;
   pont_proced  := grafo_estrut;
   while (pont_proced <> NIL) and (not (proced_enc)) do begin
      with pont_proced^ do begin
         if (prefixo_proced = prefixo_proc) and
            (nome_proced = nome_proc) and (tipo_proced = tipo_proc)
            then begin
            proced_enc := TRUE;
         end; {if}
      end; {with}
      pos_insercao := pont_proced;
      pont_proced  := pont_proced^.prox_proced;
   end; {while}
   busca_proced := proced_enc;
end; {busca_proced}
{
------------------------------------------------------------------------
}
procedure insere_proced (var grafo_estrut : t_grafo;
                         procedimento     : string;
                         tipo_proc        : t_procedimento;
                         situacao_cham    : t_chamada);
{
Descricao   : Insere um procedimento no grafo de estrutura logica
Parametros  : grafo_estrut - grafo de estrutura logica
              procedimento - procedimento a ser inserido
              tipo_proc - tipo do procedimento a ser inserido
              situacao_cham - situacao da chamada ao procedimento
Retorno     : -
Observacoes : -
}
var
   proced_pres  : boolean;
   prefixo_proc,
   nome_proc    : string;
   pos_insercao : t_grafo;

begin
   separa_pref (procedimento, tipo_proc, prefixo_proc, nome_proc);
   proced_pres := busca_proced (grafo_estrut, prefixo_proc, nome_proc,
                                tipo_proc, pos_insercao);
   if (not (proced_pres)) then begin
         inc (num_sequenc_tipo [0]);
      if (tipo_proc = DECLARACAO) then begin
         inc (num_sequenc_tipo [succ (ord (tipo_proc))]);
      end; {if}
      new (aloc_vertice);
      with aloc_vertice^ do begin
         num_sequencial  := num_sequenc_tipo [0];
         prefixo_proced  := prefixo_proc;
         nome_proced     := nome_proc;
         tipo_proced     := tipo_proc;
         seq_tipo_proced := num_sequenc_tipo [succ (ord (tipo_proc))];
         sit_chamada     := situacao_cham;
         ordem_fila      := 0;
         marca_visit     := FALSE;
         marca_orden     := FALSE;
         prefixo_renom   := STR_NULA;
         linha_inicial   := 0;
         linha_final     := 0;
         pont_desc       := NIL;
         prox_proced     := NIL;
      end; {with}
      if (pos_insercao = NIL) then begin
         grafo_estrut := aloc_vertice;
         end
      else begin
         pos_insercao^.prox_proced := aloc_vertice;
      end; {if}
   end; {if}
end; {insere_proced}
{
------------------------------------------------------------------------
}
procedure liga_proced (var grafo_estrut : t_grafo;
                       pont_proced      : t_grafo;
                       procedimento     : string;
                       tipo_proc        : t_procedimento);
{
Descricao   : Liga um procedimento em um grafo de estrutura logica
Parametros  : grafo_estrut - grafo de estrutura logica
              pont_proced - posicao do procedimento a ser inserido
              procedimento - procedimento a ser inserido
              tipo_proc - tipo do procedimento a ser inserido
Retorno     : -
Observacoes : -
}
var
   proced_pres  : boolean;
   prefixo_proc,
   nome_proc    : string;
   pos_insercao : t_grafo;

begin
   separa_pref (procedimento, tipo_proc, prefixo_proc, nome_proc);
   proced_pres := busca_proced (grafo_estrut, prefixo_proc, nome_proc,
                                tipo_proc, pos_insercao);
   if (not (proced_pres)) then begin
      if (pos_insercao = NIL) then begin
         grafo_estrut := pont_proced;
         end
      else begin
         pos_insercao^.prox_proced := pont_proced;
      end; {if}
   end; {if}
end; {liga_proced}
{
------------------------------------------------------------------------
}
procedure insere_chamada (var grafo_estrut : t_grafo;
                          proc_chamador    : string;
                          tipo_chamador    : t_procedimento;
                          proc_chamado     : string;
                          tipo_chamado     : t_procedimento;
                          tipo_lig         : t_ligacao;
                          cond_exec        : t_execucao;
                          cond_iter        : string);
{
Descricao   : Insere um chamada a procedimento no grafo de estrutura
              logica
Parametros  : grafo_estrut - grafo de estrutura logica
              proc_chamador - procedimento chamador
              proc_chamado - procedimento chamado
              tipo_lig - tipo de ligacao entre os procedimentos
              cond_exec - condicao de execucao do procedimento
              cond_iter - condicao de iteracao
Retorno     : -
Observacoes : -
}
var
   proced_pres   : boolean;
   prefixo_proc,
   nome_proc     : string;
   pos_chamado,
   pos_chamador  : t_grafo;
   pos_insercao,
   pont_insercao : t_lista_adj;

begin
   separa_pref (proc_chamado, tipo_chamado, prefixo_proc, nome_proc);
   proced_pres := busca_proced (grafo_estrut, prefixo_proc, nome_proc,
                                tipo_chamado, pos_chamado);
   if (proced_pres) then begin
      separa_pref (proc_chamador, tipo_chamador, prefixo_proc,
                   nome_proc);
      proced_pres := busca_proced (grafo_estrut, prefixo_proc,
                                   nome_proc, tipo_chamador,
                                   pos_chamador);
      if (proced_pres) then begin
         new (aloc_elem_adj);
         with aloc_elem_adj^ do begin
            if (cond_iter <> STR_NULA) and (tipo_lig = PRIMARIO)
               then begin
               inc (num_sequenc_tipo [MAX_TIPO_PROC]);
               prefixo_iter := PREF_ITER +
                  int_str (num_sequenc_tipo [MAX_TIPO_PROC],
                           MAX_TAM_SEQ);
               end
            else begin
               prefixo_iter := STR_NULA;
            end; {if}
            iteracao      := cond_iter;
            pont_proced   := pos_chamado;
            tipo_ligacao  := tipo_lig;
            cond_execucao := cond_exec;
            prox_elem_adj := NIL;
         end; {with}
         pos_insercao := pos_chamador^.pont_desc;
         if (pos_insercao = NIL) then begin
            pos_chamador^.pont_desc := aloc_elem_adj;
            end
         else begin
            pont_insercao := pos_insercao;
            while (pont_insercao <> NIL) do begin
               pos_insercao  := pont_insercao;
               pont_insercao := pont_insercao^.prox_elem_adj;
            end; {while}
            pos_insercao^.prox_elem_adj := aloc_elem_adj;
         end; {if}
      end; {if}
      if (tipo_lig = PRIMARIO) then begin
         pos_chamado^.sit_chamada := RESOLVIDA;
      end; {if}
   end; {if}
end; {insere_chamada}
{
------------------------------------------------------------------------
}
procedure subst_chamada (var grafo_estrut : t_grafo;
                         pont_chamador,
                         pont_conect      : t_grafo;
                         proc_chamado     : string);

{
Descricao   : Substitui uma chamada a procedimento em um grafo de
              estrutura logica
Parametros  : grafo_estrut - grafo de estrutura logica
              pont_chamador - posicao do procedimento chamador
              pont_conector - posicao do conector
              proc_chamado - procedimento a ser substituido
Retorno     : -
Observacoes : -
}
var
   proced_enc    : boolean;
   prefixo_proc,
   nome_proc     : string;
   pos_insercao,
   pont_insercao : t_lista_adj;

begin
   proced_enc   := FALSE;
   pos_insercao := pont_chamador^.pont_desc;
   if (pos_insercao <> NIL) then begin
      pont_insercao := pos_insercao;
      while (pont_insercao <> NIL) and (not (proced_enc)) do begin
         with pont_insercao^.pont_proced^ do begin
            separa_pref (proc_chamado, tipo_proced, prefixo_proc,
                         nome_proc);
            if (prefixo_proced = prefixo_proc) and
               (nome_proced = nome_proc) then begin
               proced_enc := TRUE;
            end; {if}
         end; {with}
         pos_insercao  := pont_insercao;
         pont_insercao := pont_insercao^.prox_elem_adj;
      end; {while}
      if (proced_enc) then begin
          pos_insercao^.pont_proced := pont_conect;
      end; {if}
   end; {if}
end; {subst_chamada}
{
------------------------------------------------------------------------
}
begin
end.
