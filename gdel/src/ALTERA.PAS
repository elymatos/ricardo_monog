{
------------------------------------------------------------------------
Modulo    : ALTERA
Descricao : Rotinas de Alteracao do Codigo Fonte
------------------------------------------------------------------------
}

unit altera;

interface
uses tipos, suporte, arquivos, estrut, analise;

procedure gera_proced (grafo_estrut      : t_grafo;
                       var arvore_proced : t_lista_niv);

procedure ordena_proced (grafo_estrut      : t_grafo;
                         var arvore_proced : t_lista_niv);

procedure renomeia_proced (grafo_estrut  : t_grafo;
                           arvore_proced : t_lista_niv);

procedure gera_programa (var programa  : t_texto;
                         var intermed  : t_arquivo_int;
                         grafo_estrut  : t_grafo;
                         arvore_proced : t_lista_niv);

implementation
{
------------------------------------------------------------------------
}
procedure gera_proced (grafo_estrut      : t_grafo;
                       var arvore_proced : t_lista_niv);
{
Descricao   : Gera a arvore de procedimentos de um grafo de estrutura
              logica
Parametros  : grafo_estrut - grafo de estrutura logica
              arvore_proced - arvore de procedimentos
Retorno     : -
Observacoes : -
}
var
   fim_orden,
   proced_enc,
   elem_aloc     : boolean;
   nivel_grafo   : integer;
   pont_proced   : t_grafo;
   pont_sucess   : t_lista_adj;
   frente_fila,
   fim_fila,
   pont_fila,
   pos_fila      : t_fila;
   lista_niv,
   pont_lista,
   pont_nivel,
   pos_insercao,
   pont_insercao : t_lista_niv;

begin
   fim_orden     := FALSE;
   arvore_proced := NIL;
   nivel_grafo   := 0;
   cria_fila (frente_fila, fim_fila);
   pont_proced := grafo_estrut;
   while (pont_proced <> NIL) do begin
      insere_fila (frente_fila, fim_fila, pont_proced);
      fim_fila^.seq_fila := 0;
      pont_proced := pont_proced^.prox_proced;
   end; {while}
   while (not (fim_orden)) do begin
      pont_fila := frente_fila;
      while (pont_fila <> NIL) do begin
         with pont_fila^ do begin
            if (seq_fila <> MAXINT) then begin
               seq_fila := 0;
            end; {if}
            if (pont_proced^.tipo_proced = CONDICAO) or
               (pont_proced^.sit_chamada <> RESOLVIDA) then begin
               seq_fila := MAXINT;
               pont_proced^.marca_orden := TRUE;
            end; {if}
         end; {with}
         pont_fila := pont_fila^.prox_elem_fila;
      end; {while}
      fim_orden   := TRUE;
      pont_proced := grafo_estrut;
      while (pont_proced <> NIL) do begin
         with pont_proced^ do begin
            if (not (marca_orden)) then begin
               fim_orden   := FALSE;
               pont_sucess := pont_desc;
               while (pont_sucess <> NIL) do begin
                  proced_enc := FALSE;
                  pont_fila  := frente_fila;
                  while (pont_fila <> NIL) and (not (proced_enc))
                     do begin
                        if (pont_sucess^.pont_proced =
                            pont_fila^.pont_proced) then begin
                            inc (pont_fila^.seq_fila);
                            proced_enc := TRUE;
                        end; {if}
                     pont_fila := pont_fila^.prox_elem_fila;
                  end; {while}
                  pont_sucess := pont_sucess^.prox_elem_adj;
               end; {while}
            end; {if}
         end; {with}
         pont_proced := pont_proced^.prox_proced;
      end; {while}
      elem_aloc  := FALSE;
      pont_lista := NIL;
      pont_fila  := frente_fila;
      while (pont_fila <> NIL) do begin
         with pont_fila^ do begin
            if (seq_fila = 0) then begin
               pont_proced^.marca_orden := TRUE;
               seq_fila := MAXINT;
               new (aloc_elem_niv);
               with aloc_elem_niv^ do begin
                  nivel     := nivel_grafo;
                  pos_horiz := 0;
                  if (pont_fila^.pont_proced^.tipo_proced = CONECTOR)
                     then begin
                     pont_proced := pont_fila^.pont_proced^.
                                    pont_desc^.pont_proced;
                     pont_proced^.marca_orden := TRUE;
                     proced_enc := FALSE;
                     pos_fila   := frente_fila;
                     while (pos_fila <> NIL) and (not (proced_enc))
                        do begin
                        if (pos_fila^.pont_proced = pont_proced)
                           then begin
                           pos_fila^.seq_fila := MAXINT;
                           proced_enc := TRUE;
                        end; {if}
                        pos_fila := pos_fila^.prox_elem_fila;
                     end; {while}
                     end
                  else begin
                     pont_proced := pont_fila^.pont_proced;
                  end; {if}
                  pont_desc     := NIL;
                  prox_elem_niv := NIL;
                  prox_nivel    := NIL;
               end; {with}
               elem_aloc    := TRUE;
               pos_insercao := pont_lista;
               if (pos_insercao = NIL) then begin
                  pont_lista := aloc_elem_niv;
                  end
               else begin
                  pont_insercao := pos_insercao;
                  while (pont_insercao <> NIL) do begin
                     pos_insercao  := pont_insercao;
                     pont_insercao := pont_insercao^.prox_elem_niv;
                  end; {while}
                  pos_insercao^.prox_elem_niv := aloc_elem_niv;
               end; {if}
            end; {if}
         end; {with}
         pont_fila := pont_fila^.prox_elem_fila;
      end; {while}
      if (elem_aloc) then begin
         new (aloc_elem_niv);
         with aloc_elem_niv^ do begin
            nivel         := nivel_grafo;
            pos_horiz     := 0;
            pont_proced   := NIL;
            pont_desc     := NIL;
            prox_elem_niv := pont_lista;
            prox_nivel    := NIL;
         end; {with}
         pos_insercao := arvore_proced;
         if (pos_insercao = NIL) then begin
            arvore_proced := aloc_elem_niv;
            end
         else begin
            pont_insercao := pos_insercao;
            while (pont_insercao <> NIL) do begin
               pos_insercao  := pont_insercao;
               pont_insercao := pont_insercao^.prox_nivel;
            end; {while}
            pos_insercao^.prox_nivel := aloc_elem_niv;
         end; {if}
         inc (nivel_grafo);
      end; {if}
   end; {while}
   desmarca_grafo (grafo_estrut);
end; {gera_proced}
{
------------------------------------------------------------------------
}
procedure ordena_proced (grafo_estrut      : t_grafo;
                         var arvore_proced : t_lista_niv);
{
Descricao   : Ordena a arvore de procedimentos
Parametros  : grafo_estrut - grafo de estrutura logica
              arvore_proced - arvore de procedimentos
Retorno     : -
Observacoes : -
}
var
   pont_troca    : t_grafo;
   pos_insercao,
   pont_insercao : t_lista_suc;
   pont_sucess   : t_lista_adj;
   pont_lista,
   pont_nivel,
   pont_prox,
   pos_troca     : t_lista_niv;

begin
   pont_lista := arvore_proced;
   while (pont_lista <> NIL) do begin
      if (pont_lista^.prox_nivel <> NIL) then begin
         pos_troca := pont_lista^.prox_nivel^.prox_elem_niv;
         end
      else begin
         pos_troca := NIL;
      end; {if}
      pont_nivel := pont_lista^.prox_elem_niv;
      while (pont_nivel <> NIL) do begin
         with pont_nivel^ do begin
            pont_sucess := pont_proced^.pont_desc;
            while (pont_sucess <> NIL) do begin
               pont_prox := pos_troca;
               while (pont_prox <> NIL) do begin
                  if (pont_prox^.pont_proced =
                         pont_sucess^.pont_proced) or
                     ((pont_sucess^.pont_proced^.tipo_proced =
                       CONECTOR) and
                      (pont_prox^.pont_proced =
                     pont_sucess^.pont_proced^.pont_desc^.pont_proced))
                       then begin
                      pont_troca := pos_troca^.pont_proced;
                      pos_troca^.pont_proced := pont_prox^.pont_proced;
                      pont_prox^.pont_proced := pont_troca;
                      new (aloc_elem_suc);
                      with aloc_elem_suc^ do begin
                         pont_nivel    := pos_troca;
                         pont_adj      := pont_sucess;
                         prox_elem_suc := NIL;
                      end; {with}
                      pos_insercao := pont_nivel^.pont_desc;
                      if (pos_insercao = NIL) then begin
                         pont_nivel^.pont_desc := aloc_elem_suc;
                         end
                      else begin
                         pont_insercao := pos_insercao;
                         while (pont_insercao <> NIL) do begin
                            pos_insercao  := pont_insercao;
                            pont_insercao :=
                               pont_insercao^.prox_elem_suc;
                         end; {while}
                         pos_insercao^.prox_elem_suc := aloc_elem_suc;
                      end; {if}
                      pos_troca := pos_troca^.prox_elem_niv;
                  end; {if}
                  pont_prox := pont_prox^.prox_elem_niv;
               end; {while}
               pont_sucess := pont_sucess^.prox_elem_adj;
            end; {while}
         end; {with}
         pont_nivel := pont_nivel^.prox_elem_niv;
      end; {while}
      pont_lista := pont_lista^.prox_nivel;
   end; {while}
end; {ordena_proced}
{
------------------------------------------------------------------------
}
procedure renomeia_proced (grafo_estrut  : t_grafo;
                           arvore_proced : t_lista_niv);
{
Descricao   : Renomeia os procedimentos declaracoes do grafo de
              estrutura logica
Parametros  : grafo_estrut - grafo de estrutura logica
              arvore_proced - arvore de procedimentos
Retorno     : -
Observacoes : -
}
var
   letra_proc   : char;
   prefixo_proc : string;
   seq_desc     : integer;
   pont_sucess  : t_lista_suc;
   pont_lista,
   pont_nivel   : t_lista_niv;

begin
   pont_lista := arvore_proced;
   while (pont_lista <> NIL) do begin
      letra_proc := chr (pont_lista^.nivel + 65);
      pont_nivel := pont_lista^.prox_elem_niv;
      while (pont_nivel <> NIL) do begin
         with pont_nivel^ do begin
            if (pont_lista^.nivel = 0) then begin
               prefixo_proc := letra_proc;
               with pont_nivel^.pont_proced^ do begin
                  prefixo_renom := prefixo_proc;
               end; {with}
               end
            else begin
               prefixo_proc := pont_proced^.prefixo_renom;
            end; {if}
            seq_desc    := 1;
            pont_sucess := pont_desc;
            while (pont_sucess <> NIL) do begin
               with pont_sucess^.pont_nivel^ do begin
                  pont_proced^.prefixo_renom :=
                     succ (letra_proc) +
                     copy (prefixo_proc, 2, length (prefixo_proc)) +
                     int_str (seq_desc, 0);
               end; {with}
               inc (seq_desc);
               pont_sucess := pont_sucess^.prox_elem_suc;
            end; {while}
         end; {with}
         pont_nivel := pont_nivel^.prox_elem_niv;
      end; {while}
      pont_lista := pont_lista^.prox_nivel;
   end; {while}
end; {renomeia_proced}
{
------------------------------------------------------------------------
}
procedure gera_programa (var programa  : t_texto;
                         var intermed  : t_arquivo_int;
                         grafo_estrut  : t_grafo;
                         arvore_proced : t_lista_niv);
{
Descricao   : Gera um novo programa fonte
Parametros  : programa - identificador do programa
              intermed - identificador do arquivo intermediario
              grafo_estrut - grafo de estrutura logica
              arvore_proced - arvore de procedimentos
Retorno     : -
Observacoes : -
}
var
   ind1,
   num_ident     : integer;
   num_linha,
   lin_inicial,
   lin_final,
   num_sequencia : longint;
   proced_pres   : boolean;
   procedimento,
   prefixo_proc,
   nome_proc,
   linha_txt     : string;
   linha_int     : t_linha_int;
   pos_insercao  : t_grafo;
   pont_lista,
   pont_nivel    : t_lista_niv;
   pont_ident,
   lista_ident   : t_lista_pal;

begin
   num_linha  := 0;
   pont_lista := arvore_proced;
   while (pont_lista <> NIL) do begin
      pont_nivel := pont_lista^.prox_elem_niv;
      while (pont_nivel <> NIL) do begin
         with pont_nivel^ do begin
            lin_inicial := pont_proced^.linha_inicial;
            lin_final   := pont_proced^.linha_final;
            if (num_linha = 0) then begin
               copia_int_txt (intermed, programa, linha_int, num_linha,
                              1, (lin_inicial - 1));
               num_sequencia := lin_inicial;
            end; {if}
            num_linha := lin_inicial;
            while (num_linha <= lin_final) do begin
                le_linha_int (intermed, linha_int, num_linha);
                linha_txt := linha_int;
                if (not (linha_coment (linha_int))) then begin
                   separa_ident (linha_int, lista_ident, num_ident);
                   pont_ident := ident_lista (lista_ident, 'PERFORM');
                   if (linha_proced (linha_int)) or (pont_ident <> NIL)
                      then begin
                      if (linha_proced (linha_int)) then begin
                         procedimento := lista_ident^.palavra;
                         end
                      else begin
                         procedimento :=
                            lista_ident^.prox_palav^.palavra;
                      end; {if}
                      separa_pref (procedimento, DECLARACAO,
                                   prefixo_proc, nome_proc);
                      proced_pres :=
                         busca_proced (grafo_estrut, prefixo_proc,
                                       nome_proc, DECLARACAO,
                                       pos_insercao);
                      if (proced_pres) then begin
                         if (linha_proced (linha_int)) then begin
                            ind1      := pos (procedimento, linha_int);
                            linha_txt :=
                               copy (linha_int, 1, (ind1 - 1)) +
                               pos_insercao^.prefixo_renom +
                               DELIM_PREF + nome_proc + PONTO;
                            pos_insercao^.prefixo_proced :=
                               pos_insercao^.prefixo_renom;
                               end
                         else begin
                            ind1      := pos (procedimento, linha_int);
                            linha_txt :=
                               copy (linha_int, 1, (ind1 - 1)) +
                               pos_insercao^.prefixo_renom +
                               DELIM_PREF + nome_proc;
                         end; {if}
                      end; {if}
                   end; {if}
                end; {if}
                delete (linha_txt, 1, 6);
                linha_txt := int_str (num_sequencia * 100, 6) + BRANCO +
                   linha_txt;
                grava_linha_txt (programa, linha_txt);
                inc (num_sequencia);
            end; {while}
         end; {with}
         pont_nivel := pont_nivel^.prox_elem_niv;
      end; {while}
      pont_lista := pont_lista^.prox_nivel;
   end; {while}
end; {gera_programa}
{
------------------------------------------------------------------------
}
begin
end.
