program busca1;
{Objetivo : Busca em Largura em Grafo G(X,U) conexo nao-orientado}
{Autor    : Ricardo Matos                                        }

uses Crt;
{$I-}
Const
  NMaxVertices = 50;
  tab_letras : array [1..8] of char = ('a','b','c','d','e','f','g','h');
Type
  TipoPontElemento = ^TipoElemento;

  TipoElemento = Record
                   IdVertice : Integer;
                   tipo      : integer;
                   ramo      : integer;
                   Proximo   : TipoPontElemento;
                 End;

  TipoVertice = Record
                  Elemento     : Integer;
                  nome         : string;
                  nome_novo    : string[255];
                  OrdemNaFila  : Integer;
                  Marcado      : Boolean;
                  marca_dem    : boolean;
                  marca_ren : boolean;
                  VertAdjacente: TipoPontElemento;
                End;

Var
  Grafo   : Array [1..NMaxVertices] of TipoVertice;
  Fila, vetor_soma : Array [1..NMaxVertices] of Integer;
  FrenteFila, FimFila : Integer;
  V1 : TipoVertice;
  TopoHeap : Pointer;
  WLista : TipoPontElemento;
  tipo_arco, ramo_arco, W : Integer;
  saida : text;
  nome_vert : string;

  function IntToStr(i: integer): string;
  var
    s: string;
  begin
    Str(i, s);
    IntToStr := s;
  end;

  Procedure InicializaGrafo;
  Var I : Integer;
  Begin
    For I := 1 to NMaxVertices do
        With Grafo[I] do Begin
          Elemento := 0;
          nome := '';
          nome_novo := '';
          Marcado := FALSE;
          marca_dem := false;
          marca_ren := false;
          OrdemNaFila := 0;
          VertAdjacente := NIL;
        End;
  End;

  Procedure desmarca_Grafo;
  Var I : Integer;
  Begin
    For I := 1 to NMaxVertices do
        With Grafo[I] do Begin
          Marcado := FALSE;
          OrdemNaFila := 0;
        End;
  End;

  Procedure procura (nome_vert : string; var posicao : integer);
  Var I : Integer;
      achou_nome : boolean;
  Begin
    i := 1;
    achou_nome := false;
    posicao := 0;
    while (i <= nmaxvertices) and (not achou_nome) do begin
        With Grafo[I] do Begin
          if (nome = nome_vert) then begin
             achou_nome := true;
             posicao := i;
          end; {if}
          inc (i);
        End; {with}
     end; {while}
  End; {procura}

  Procedure InsereVertice(Vertice:Integer; var ListaAdj:TipoPontElemento;
             tipo_arco, ramo : integer);
  Var
    PosicaoInsere, PosicaoAnterior,
    NovoVertice : TipoPontElemento;
    InicioLista : TipoElemento;
    AchouPosicao : Boolean;
  Begin
    InicioLista.IdVertice := 0;
    InicioLista.Proximo := ListaAdj;
    New(NovoVertice);
    NovoVertice^.IdVertice := Vertice;
    novovertice^.tipo := tipo_arco;
    novovertice^.ramo := ramo;
    NovoVertice^.Proximo := NIL;
    PosicaoAnterior := @InicioLista;
    If ListaAdj = NIL Then ListaAdj := NovoVertice
    Else Begin
      PosicaoInsere := ListaAdj;
      AchouPosicao := False;
      While (PosicaoInsere <> NIL) and (not AchouPosicao) do Begin
        If (PosicaoInsere^.IdVertice <= Vertice) Then Begin
           PosicaoAnterior := PosicaoInsere;
           PosicaoInsere := PosicaoInsere^.Proximo
        End
        Else AchouPosicao := TRUE;
      End;
      PosicaoAnterior^.Proximo := NovoVertice;
      NovoVertice^.Proximo := PosicaoInsere;
      ListaAdj := InicioLista.Proximo;
    End;
  End;


  Procedure LerGrafo;
  Var
    tipo_arco, ramo, posicao, numero, W,V : Integer;
    nome_orig, nome_dest, NomeArqEntrada : String;
    ArqEntrada : Text;

  Begin
    ClrScr;
    InicializaGrafo;
    numero := 0;
{    Write('Arquivo de Entrada : '); ReadLn(NomeArqEntrada);
    Assign(ArqEntrada, NomeArqEntrada + '.txt'); }
    assign (arqentrada, 'prog4.txt');
    Reset(ArqEntrada);
    If (IOResult <> 0) Then Begin
       WriteLn(saida, 'Erro no Arquivo de Entrada.');
       Halt;
    End;
    While not Eof(ArqEntrada) Do Begin
       ReadLn(ArqEntrada, nome_orig);
       ReadLn(ArqEntrada, nome_dest);
       ReadLn(ArqEntrada, tipo_arco, ramo);
       readln(arqentrada);
       procura (nome_orig, posicao);
       if (posicao = 0) then begin
          inc (numero);
          v := numero; end
       else begin
          v := posicao;
       end; {if}
       procura (nome_dest, posicao);
       if (posicao = 0) then begin
          inc (numero);
          w := numero; end
       else begin
          w := posicao;
       end; {if}
       If not ((V in [1..NMaxVertices])
               and (W in [1..NMaxVertices])) Then Begin
          WriteLn(saida, 'Aresta Invalida. V = ',nome_orig,' W = ',nome_dest);
          Halt;
       End;
       Grafo[V].Elemento := V;
       grafo[v].nome := nome_orig;
       Grafo[W].Elemento := W;
       grafo[w].nome := nome_dest;
       InsereVertice(W,Grafo[V].VertAdjacente, tipo_arco, ramo);
    End;
    Close(ArqEntrada);
  End;

  Procedure Explorar(V,W, tipo, ramo : Integer);
  Begin
  End;

  Procedure Inserir(var V : TipoVertice);
  Begin
    With V do Begin
      Fila[FimFila] := Elemento;
      OrdemNaFila := FimFila;
      Inc(FimFila);
    End;
  End;

  Procedure Retirar(var V : TipoVertice);
  Begin
    Fila[FrenteFila] := 0;
    Inc(FrenteFila);
    V.OrdemNaFila := 0;
  End;

  function busca (nome_vert : string) : boolean;
var
  achou_vert : boolean;
begin
   desmarca_grafo;
   FillChar(Fila,SizeOf(Fila),#00);
   FrenteFila := 1; FimFila := 1;
   Grafo[1].Marcado := TRUE;
   Inserir(Grafo[1]);
   achou_vert := false;
   While (FrenteFila <> FimFila) and (not achou_vert) Do Begin
      With Grafo[Fila[FrenteFila]] Do Begin
         WLista := VertAdjacente;
         While (WLista <> NIL) and (not achou_vert) do Begin
            if (wlista^.tipo = 1) then begin
               W := WLista^.IdVertice;
               tipo_arco := wlista^.tipo;
               ramo_arco := wlista^.ramo;
               if (grafo[w].nome = nome_vert) then begin
                  achou_vert := true; end
               else begin
                  If not(Grafo[W].Marcado) Then Begin
                     Explorar(Elemento,Grafo[W].Elemento,
                              tipo_arco, ramo_arco);
                     Grafo[W].Marcado := TRUE;
                     Inserir(Grafo[W]); end
                  Else begin
                     If Grafo[W].OrdemNaFila <> 0 Then begin
                        Explorar(Elemento,Grafo[W].Elemento,
                                 tipo_arco, ramo_arco);
                     end; {if}
                  end; {if}
               end; {if}
            End; {if}
            WLista := Wlista^.Proximo;
         end; {while}
      End; {with}
      Retirar(Grafo[Fila[FrenteFila]]);
   End; {while}
   busca := achou_vert;
end; {busca}

procedure demoulion;
var i, j : integer;
    fim, fim_adj : boolean;
begin
   FillChar(vetor_soma,SizeOf(vetor_soma),#00);
   fim := false;
   while (not fim) do begin
      for i := 1 to nmaxvertices do begin
          if (vetor_soma [i] <> MAXINT) then begin
             vetor_soma [i] := 0;
          end; {if}
          with grafo [i] do begin
             if (copy (nome, 1, 1) = 'i') then begin
                vetor_soma [i] := MAXINT;
                marca_dem := TRUE;
             end; {if}
          end; {with}
      end; {for}
      fim := true;
      for i := 1 to nmaxvertices do begin
          with grafo[i] do begin
             if (not marca_dem) then begin
                fim := false;
                WLista := VertAdjacente;
                While (WLista <> NIL) do Begin
                   if (copy (grafo[wlista^.idvertice].nome, 1, 1) <> 'i')
                      then begin
                      inc (vetor_soma [wlista^.idvertice]);
                   end; {if}
                   WLista := Wlista^.Proximo;
                end; {while}
             end; {if}
          end; {with}
      end; {for}
      for i := 1 to nmaxvertices do begin
          if (vetor_soma [i] = 0) then begin
             grafo [i].marca_dem := true;
             vetor_soma [i] := MAXINT;
             write (grafo[i].nome:7);
          end; {if}
      end; {for}
      writeln;
   end; {while}
end; {demoulion}

procedure renumera;
var i, j, nivel, pos_irmao : integer;
    fim, fim_adj : boolean;
    numer : string;
begin
   FillChar(vetor_soma,SizeOf(vetor_soma),#00);
   for i := 1 to nmaxvertices do begin
       grafo[i].marca_dem := false;
   end; {for}
   nivel := 1;
   fim := false;
   while (not fim) do begin
      for i := 1 to nmaxvertices do begin
          if (vetor_soma [i] <> MAXINT) then begin
             vetor_soma [i] := 0;
          end; {if}
          with grafo [i] do begin
             if (copy (nome, 1, 1) = 'i') or (copy (nome, 1, 2) = 'cn') or
                (elemento = 0) then begin
                vetor_soma [i] := MAXINT;
                marca_dem := TRUE;
             end; {if}
          end; {with}
      end; {for}
      fim := true;
      for i := 1 to nmaxvertices do begin
          with grafo[i] do begin
             if (not marca_dem) then begin
                fim := false;
                WLista := VertAdjacente;
                While (WLista <> NIL) do Begin
                   if (copy (grafo[wlista^.idvertice].nome, 1, 1) <> 'i')
                      and (copy (grafo[wlista^.idvertice].nome, 1, 2) <> 'cn')
                      then begin
                      inc (vetor_soma [wlista^.idvertice]);
                   end; {if}
                   WLista := Wlista^.Proximo;
                end; {while}
             end; {if}
          end; {with}
      end; {for}
      pos_irmao := 1;
      numer := '';
      for i := 1 to nmaxvertices do begin
          if (vetor_soma [i] = 0) then begin
             vetor_soma [i] := MAXINT;
             with grafo [i] do begin
                if  (numer <> copy (nome_novo, 1, nivel - 1)) then begin
                    numer := copy (nome_novo, 1, nivel - 1);
                    pos_irmao := 1;
                end; {if}
                marca_dem := true;
                insert (tab_letras [nivel], nome_novo, 1);
                if  (nivel > 1) then begin
                    nome_novo := nome_novo + inttostr (pos_irmao);
                    inc (pos_irmao);
                    wlista := vertadjacente;
                    while (wlista <> NIL) do begin
                       if  (not grafo[wlista^.idvertice].marca_ren)
                            then begin
                               grafo[wlista^.idvertice].nome_novo :=
                                 grafo [wlista^.idvertice].nome_novo +
                                 copy (nome_novo, 2, length (nome_novo));
                               grafo[wlista^.idvertice].marca_ren := true;
                               end
                       else begin
                               grafo[wlista^.idvertice].nome_novo :=
                                 copy (nome_novo, 2, length (nome_novo));
                       end; {if}
                       wlista := wlista^.proximo;
                    end; {while}
                end; {if}
                write (nome_novo:7);
             end; {with}
          end; {if}
      end; {for}
      inc (nivel);
      writeln;
   end; {while}
end; {renumera}

Begin
  assign (saida,'');
  rewrite (saida);
  Mark(TopoHeap);
  LerGrafo;
  demoulion;
  renumera;
  write ('Procedimento : '); readln (nome_vert);
  while (nome_vert <> '') do begin
     if busca (nome_vert) then begin
        writeln ('Presente'); end
     else begin
        writeln ('Ausente');
     end; {if}
     write ('Procedimento : '); readln (nome_vert);
  end; {while}
  Release(TopoHeap);
  Writeln (saida, 'Fim de Execucao'); readln;
  close (saida);
End.
