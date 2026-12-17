{
------------------------------------------------------------------------
Modulo    : DISTRIB
Descricao : Rotinas de Distribuicao Bidimensional
------------------------------------------------------------------------
}

unit distrib;

interface
uses tipos, estrut;

procedure ordena_nivel (grafo_estrut    : t_grafo;
                        var lista_nivel : t_lista_niv);

procedure gera_arvore (grafo_estrut    : t_grafo;
                       lista_nivel     : t_lista_niv;
                       var arvore_diag : t_lista_niv);

procedure calc_pos_diag (grafo_estrut    : t_grafo;
                         var arvore_diag : t_lista_niv;
                         var pos_horiz   : integer);

implementation
{
------------------------------------------------------------------------
}
procedure ordena_nivel (grafo_estrut    : t_grafo;
                        var lista_nivel : t_lista_niv);
{
Descricao   : Ordena um grafo de estrutura logica por niveis
Parametros  : grafo_estrut - grafo a ser ordenado
              lista_nivel - lista de procedimentos por nivel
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
   pont_fila     : t_fila;
   lista_niv,
   pont_lista,
   pont_nivel,
   pos_insercao,
   pont_insercao : t_lista_niv;

begin
   fim_orden   := FALSE;
   lista_nivel := NIL;
   nivel_grafo := 0;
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
            if (pont_proced^.sit_chamada <> RESOLVIDA) then begin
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
                  nivel         := nivel_grafo;
                  pos_horiz     := 0;
                  pont_proced   := pont_fila^.pont_proced;
                  pont_desc     := NIL;
                  prox_elem_niv := NIL;
                  prox_nivel    := NIL;
               end; {with}
               elem_aloc := TRUE;
               aloc_elem_niv^.prox_elem_niv := pont_lista;
               pont_lista := aloc_elem_niv;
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
         pos_insercao := lista_nivel;
         if (pos_insercao = NIL) then begin
            lista_nivel := aloc_elem_niv;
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
end; {ordena_nivel}
{
------------------------------------------------------------------------
}
procedure gera_arvore (grafo_estrut    : t_grafo;
                       lista_nivel     : t_lista_niv;
                       var arvore_diag : t_lista_niv);
{
Descricao   : Gera a arvore de diagrama
Parametros  : grafo_estrut - grafo de estrutura logica
              lista_nivel - lista de procedimentos por nivel
              arvore_diag - arvore de diagrama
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
   copia_nivel (grafo_estrut, lista_nivel, arvore_diag);
   pont_lista := arvore_diag;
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
                         pont_sucess^.pont_proced) and
                     (pont_sucess^.tipo_ligacao = PRIMARIO) then begin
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
end; {gera_arvore}
{
------------------------------------------------------------------------
}
procedure calc_pos_diag (grafo_estrut    : t_grafo;
                         var arvore_diag : t_lista_niv;
                         var pos_horiz   : integer);
{
Descricao   : Calcula a posicao horizontal dos elementos da
              arvore de diagrama
Parametros  : grafo_estrut - grafo de estrutura logica
              arvore_diag - arvore de diagrama
              pos_horiz - posicao horizontal `a direita
Retorno     : -
Observacoes : -
}
var
   pos_elem    : integer;
   pont_sucess : t_lista_suc;
   pont_diag   : t_lista_niv;

begin
   pos_elem := pos_horiz;
   arvore_diag^.pos_horiz := pos_horiz;
   pont_sucess := arvore_diag^.pont_desc;
   if (pont_sucess <> NIL) then begin
      while (pont_sucess <> NIL) do begin
         calc_pos_diag (grafo_estrut, pont_sucess^.pont_nivel,
                        pos_horiz);
         pont_sucess := pont_sucess^.prox_elem_suc;
         inc (pos_horiz, DIST_DIAG);
      end; {while}
      dec (pos_horiz, DIST_DIAG);
      pos_elem := ((pos_horiz - pos_elem) div 2) + pos_elem;
      arvore_diag^.pos_horiz := pos_elem;
      pos_elem  := pos_horiz;
      pont_diag := arvore_diag^.prox_elem_niv;
      while (pont_diag <> NIL) do begin
         inc (pos_elem, DIST_DIAG);
         pont_diag^.pos_horiz := pos_elem;
         pont_diag := pont_diag^.prox_elem_niv;
      end; {while}
   end; {if}
end; {calc_pos_diag}
{
------------------------------------------------------------------------
}
begin
end.
