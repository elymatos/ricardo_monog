program busca;
{Objetivo : Busca em Largura em Grafo G(X,U) conexo nao-orientado}
{Autor    : Ricardo Matos                                        }

uses Crt;
{$I-}
Const
  NMaxVertices = 50;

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
                  OrdemNaFila  : Integer;
                  Marcado      : Boolean;
                  VertAdjacente: TipoPontElemento;
                End;

Var
  Grafo   : Array [1..NMaxVertices] of TipoVertice;
  Fila   : Array [1..NMaxVertices] of Integer;
  FrenteFila, FimFila : Integer;
  V1 : TipoVertice;
  TopoHeap : Pointer;
  WLista : TipoPontElemento;
  tipo_arco, ramo_arco, W : Integer;
  entrada, saida : text;

  Procedure InicializaGrafo;
  Var I : Integer;
  Begin
    For I := 1 to NMaxVertices do
        With Grafo[I] do Begin
          Elemento := 0;
          nome := '';
          Marcado := FALSE;
          OrdemNaFila := 0;
          VertAdjacente := NIL;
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
    assign (arqentrada, 'prog3.txt');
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
       WriteLn(saida, 'Arco (',nome_orig,',',nome_dest,') lido');
    End;
    Close(ArqEntrada);
  End;

  Procedure Explorar(V,W, tipo, ramo : Integer);
  Begin
    writeln (saida);
    Writeln (saida, 'Aresta : [',grafo[V].nome,',',grafo[W].nome,'] ');
    write (saida, 'Tipo: ');
    case tipo of
        1 : begin
               writeln (saida, 'Primario');
            end;
        2 : begin
              writeln (saida, 'Secundario');
            end;
        3 : begin
              writeln (saida, 'Iteracao Primario');
            end;
        4 : begin
              writeln (saida, 'Iteracao Secundario');
            end;
    end; {case}
    write(saida, 'Ramo: ');
    case ramo of
        1 : begin
               writeln (saida, 'Verdadeiro');
            end;
        2 : begin
               writeln (saida, 'Falso');
            end;
        3 : begin
               writeln (saida, 'N/A');
            end;
    end; {case}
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

Begin
  assign (saida,'');
  rewrite (saida);
  assign (entrada,'');
  reset (entrada);
  Mark(TopoHeap);
  FillChar(Fila,SizeOf(Fila),#00);
  LerGrafo;
  FrenteFila := 1; FimFila := 1;
  Grafo[1].Marcado := TRUE;
  Inserir(Grafo[1]);
  While (FrenteFila <> FimFila) Do Begin
    With Grafo[Fila[FrenteFila]] Do Begin
      writeln (saida, '-------------------------------------------');
      Writeln (saida, 'Explorando vertice ',nome); readln (entrada);
      WLista := VertAdjacente;
      While (WLista <> NIL) do Begin
       if (wlista^.tipo = 1) then begin
        W := WLista^.IdVertice;
        tipo_arco := wlista^.tipo;
        ramo_arco := wlista^.ramo;
        If not(Grafo[W].Marcado) Then Begin
           Explorar(Elemento,Grafo[W].Elemento,tipo_arco, ramo_arco);
           Grafo[W].Marcado := TRUE;
           Inserir(Grafo[W]);
        End
        Else
           If Grafo[W].OrdemNaFila <> 0 Then
              Explorar(Elemento,Grafo[W].Elemento,tipo_arco, ramo_arco);
       end;
        WLista := Wlista^.Proximo;
      End;
    End;
    Retirar(Grafo[Fila[FrenteFila]]);
  End;
  Release(TopoHeap);
  Writeln (saida, 'Fim de Execucao');
  close (saida);
  close (entrada);
End.
