{
------------------------------------------------------------------------
Modulo    : DIAGRAM
Descricao : Rotinas de Geracao do Diagrama
------------------------------------------------------------------------
}

unit diagram;

interface
uses tipos;

procedure gera_diagrama (var diagrama : t_texto;
                         grafo_estrut : t_grafo;
                         arvore_diag  : t_lista_niv);

implementation
{
------------------------------------------------------------------------
}
procedure gera_diagrama (var diagrama : t_texto;
                         grafo_estrut : t_grafo;
                         arvore_diag  : t_lista_niv);
{
Descricao   : Gera o diagrama de estrutura logica
Parametros  : diagrama - identificador do diagrama
              grafo_estrut - grafo de estrutura logica
              arvore_diag - arvore de diagrama
Retorno     : -
Observacoes : -
}
var
   ind1,
   pos1,
   pos2,
   pos3,
   pos_impres   : integer;
   procedimento : string;
   pont_lista,
   pont_nivel,
   pont_antec,
   pos_antec    : t_lista_niv;
   pont_sucess  : t_lista_suc;

begin
   pos_antec  := NIL;
   pont_lista := arvore_diag;
   while (pont_lista <> NIL) do begin
      for ind1 := 1 to 3 do begin
         pos_impres := 0;
         pont_nivel := pont_lista^.prox_elem_niv;
         while (pont_nivel <> NIL) do begin
            procedimento := pont_nivel^.pont_proced^.prefixo_proced;
            pos1 := pont_nivel^.pos_horiz;
            if (pos1 = 0) then begin
               pos1 := length (procedimento) div 2;
            end; {if}
            while (pos_impres < pos1) do begin
               write (diagrama, BRANCO);
               inc (pos_impres);
            end; {for}
            write (diagrama, TRACO_VERT);
            inc (pos_impres);
            if (ind1 = 2) then begin
               pont_antec := pos_antec;
               while (pont_antec <> NIL) do begin
                  pont_sucess := pont_antec^.pont_desc;
                  while (pont_sucess <> NIL) do begin
                     if (pont_sucess^.pont_adj^.pont_proced =
                         pont_nivel^.pont_proced) then begin
                        write (diagrama,
                               pont_sucess^.pont_adj^.prefixo_iter);
                        inc (pos_impres,
                         length (pont_sucess^.pont_adj^.prefixo_iter));
                     end; {if}
                     pont_sucess := pont_sucess^.prox_elem_suc;
                  end; {while}
                  pont_antec := pont_antec^.prox_elem_niv;
               end; {while}
            end; {if}
            pont_nivel := pont_nivel^.prox_elem_niv;
         end; {while}
           writeln (diagrama);
      end; {for}
      pos_antec  := pont_lista^.prox_elem_niv;
      pos_impres := 0;
      pont_nivel := pont_lista^.prox_elem_niv;
      while (pont_nivel <> NIL) do begin
         with pont_nivel^ do begin
            pos1 := MAXINT;
            pos3 := 0;
            pont_sucess := pont_desc;
            while (pont_sucess <> NIL) do begin
               if (pos1 = MAXINT) then begin
                  pos1 := pont_sucess^.pont_nivel^.pos_horiz;
               end; {if}
               pos3 := pont_sucess^.pont_nivel^.pos_horiz;
               pont_sucess := pont_sucess^.prox_elem_suc;
            end; {while}
            procedimento := pont_proced^.prefixo_proced;
            pos2 := pont_nivel^.pos_horiz -
                    (length (procedimento) div 2);
            if (pos1 = MAXINT) or (pos1 = pos3) then begin
               pos1 := pos2;
            end; {if}
            if (pos1 = 0) then begin
               pos1 := length (procedimento) div 2;
            end; {if}
            inc (pos3);
            while (pos_impres < pos1) do begin
               write (diagrama, BRANCO);
               inc (pos_impres);
            end; {while}
            while (pos_impres < pos2) do begin
               write (diagrama, TRACO_HORIZ);
               inc (pos_impres);
            end; {while}
            write (diagrama, procedimento);
            inc (pos_impres, length (procedimento));
            while (pos_impres < pos3) do begin
               write (diagrama, TRACO_HORIZ);
               inc (pos_impres);
            end; {while}
         end; {with}
         pont_nivel := pont_nivel^.prox_elem_niv;
      end; {while}
      writeln (diagrama);
      pont_lista := pont_lista^.prox_nivel;
   end; {while}
end; {gera_diagrama}
{
------------------------------------------------------------------------
}
begin
end.
