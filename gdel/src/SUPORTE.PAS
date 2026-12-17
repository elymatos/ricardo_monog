{
------------------------------------------------------------------------
Modulo    : SUPORTE
Descricao : Rotinas de Suporte
------------------------------------------------------------------------
}
 
unit suporte;
 
interface
uses tipos;
 
procedure erro (cod_erro : integer);
 
function  int_str (valor   : longint;
                   tamanho : integer) : string;
 
procedure lista_grafo (grafo_estrut : t_grafo);
 
procedure lista_niveis (grafo_estrut : t_grafo;
                        lista_nivel  : t_lista_niv);
 
procedure lista_diagrama (grafo_estrut : t_grafo;
                          lista_diag   : t_lista_niv);
 
implementation
{
------------------------------------------------------------------------
}
procedure erro (cod_erro : integer);
{
Descricao   : Exibe mensagem de erro
Parametros  : cod_erro - codigo do erro
Retorno     : -
Observacoes : -
}
begin
   writeln (saida, 'Erro Fatal : ', cod_erro);
   halt (1);
end; {erro}
{
------------------------------------------------------------------------
}
function  int_str (valor   : longint;
                   tamanho : integer) : string;
{
Descricao   : Converte um valor inteiro para string
Parametros  : valor - valor a ser convertido
              tamanho - tamanho da string resultante
Retorno     : string contendo o valor preenchido com zeros `a esquerda
Observacoes : -
}
var
   str_aux : string;
 
begin
   str (valor:tamanho, str_aux);
   while pos (BRANCO, str_aux) > 0 do begin
      str_aux [pos (BRANCO, str_aux)] := '0';
   end; {while}
   int_str := str_aux;
end; {int_str}
{
------------------------------------------------------------------------
}
procedure lista_grafo (grafo_estrut : t_grafo);
{
Descricao   : Lista um grafo de estrutura logica
Parametros  : grafo_estrut - grafo a ser listado
Retorno     : -
Observacoes : -
}
var
   pont_proced : t_grafo;
   pont_sucess : t_lista_adj;
 
begin
   pont_proced := grafo_estrut;
   while (pont_proced <> NIL) do begin
      with pont_proced^ do begin
         writeln (saida, 'Procedimento : ', prefixo_proced +
                  DELIM_PREF + nome_proced);
         writeln (saida, 'Num sequencial: ', num_sequencial);
         write (saida, 'Tipo: ');
         case ord (tipo_proced) of
            0 : writeln (saida, 'DECLARACAO');
            1 : writeln (saida, 'CONDICAO');
            2 : writeln (saida, 'CONECTOR');
         end; {case}
         writeln (saida, 'Seq tipo: ', seq_tipo_proced);
         write (saida, 'Sit chamada: ');
         case ord (sit_chamada) of
            0 : writeln (saida, 'RESOLVIDA');
            1 : writeln (saida, 'PENDENTE');
         end; {case}
         writeln (saida, 'Ordem fila: ', ordem_fila);
         writeln (saida, 'Marca visit: ', marca_visit);
         writeln (saida);
      end; {whit}
      writeln (saida, 'Filhos:');
      pont_sucess := pont_proced^.pont_desc;
      while (pont_sucess <> NIL) do begin
         with pont_sucess^ do begin
            writeln (saida, pont_proced^.prefixo_proced + DELIM_PREF +
                     pont_proced^.nome_proced);
            writeln (saida, 'Prefixo iter: ',prefixo_iter);
            writeln (saida, 'Iteracao: ',iteracao);
            write (saida, 'Tipo ligacao: ');
            case ord (tipo_ligacao) of
               0 : writeln (saida, 'PRIMARIO');
               1 : writeln (saida, 'SECUNDARIO');
            end; {case}
            write (saida, 'Cond execucao: ');
            case ord (cond_execucao) of
               0 : writeln (saida, 'VERDADEIRO');
               1 : writeln (saida, 'FALSO');
               2 : writeln (saida, 'N_A');
            end; {case}
         end; {with}
         pont_sucess := pont_sucess^.prox_elem_adj;
         writeln (saida);
      end; {while}
      writeln (saida);
      pont_proced := pont_proced^.prox_proced;
   end; {while}
end; {lista_grafo}
{
------------------------------------------------------------------------
}
procedure lista_niveis (grafo_estrut : t_grafo;
                        lista_nivel  : t_lista_niv);
{
Descricao   : Lista um grafo de estrutura logica ordenado por niveis
Parametros  : grafo_estrut - grafo a ser listado
              lista_nivel - lista de procedimentos por nivel
Retorno     : -
Observacoes : -
}
var
   pont_lista,
   pont_nivel : t_lista_niv;
 
begin
   pont_lista := lista_nivel;
   while (pont_lista <> NIL) do begin
     write (saida, 'Nivel : ', pont_lista^.nivel:3, ' - ');
      with pont_lista^.prox_elem_niv^ do begin
         pont_nivel := pont_lista^.prox_elem_niv;
         while (pont_nivel <> NIL) do begin
            with pont_nivel^ do begin
               write (saida, pont_proced^.prefixo_renom:8,
                      pont_nivel^.pos_horiz:3);
            end; {with}
            pont_nivel := pont_nivel^.prox_elem_niv;
         end; {while}
      end; {with}
      writeln (saida);
      pont_lista := pont_lista^.prox_nivel;
   end; {while}
end; {lista_niveis}
{
------------------------------------------------------------------------
}
procedure lista_diagrama (grafo_estrut : t_grafo;
                          lista_diag   : t_lista_niv);
{
Descricao   : Lista uma arvore de diagrama
Parametros  : grafo_estrut - grafo de estrutura logica
              lista_diag - arvore de diagrama
Retorno     : -
Observacoes : -
}
var
   pont_sucess : t_lista_suc;
   pont_lista,
   pont_nivel  : t_lista_niv;
 
begin
   pont_lista := lista_diag;
   while (pont_lista <> NIL) do begin
     write (saida, 'Nivel : ', pont_lista^.nivel:3, ' - ');
      with pont_lista^.prox_elem_niv^ do begin
         pont_nivel := pont_lista^.prox_elem_niv;
         while (pont_nivel <> NIL) do begin
            with pont_nivel^ do begin
               write (saida, BRANCO + ABRE_LISTA,
                      pont_proced^.prefixo_renom,
                      BRANCO + INDICAT_SUCES);
               pont_sucess := pont_desc;
               while (pont_sucess <> NIL) do begin
                  write (saida, BRANCO,
                  pont_sucess^.pont_nivel^.pont_proced^.prefixo_renom);
                  pont_sucess := pont_sucess^.prox_elem_suc;
               end; {while}
               write (saida, FECHA_LISTA);
            end; {with}
            pont_nivel := pont_nivel^.prox_elem_niv;
         end; {while}
      end; {with}
      writeln (saida);
      pont_lista := pont_lista^.prox_nivel;
   end; {while}
end; {lista_diagrama}
{
------------------------------------------------------------------------
}
begin
end.
