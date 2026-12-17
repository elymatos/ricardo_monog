{
------------------------------------------------------------------------
Modulo    : ARQUIVOS
Descricao : Rotinas de Entrada/Saida
------------------------------------------------------------------------
}

unit arquivos;

interface
uses tipos, suporte;

procedure cria_texto (var texto  : t_texto;
                      nome_texto : string);

procedure cria_intermed (var intermed  : t_arquivo_int;
                         nome_intermed : string);

procedure abre_texto (var texto  : t_texto;
                      nome_texto : string);

procedure abre_intermed (var intermed  : t_arquivo_int;
                         nome_intermed : string);

procedure le_linha_txt (var texto     : t_texto;
                        var linha_txt : string);

procedure le_linha_int (var intermed  : t_arquivo_int;
                        var linha_int : t_linha_int;
                        var num_linha : longint);

procedure grava_linha_int (var intermed  : t_arquivo_int;
                           var linha_int : t_linha_int;
                           var num_linha : longint);

procedure grava_linha_txt (var texto     : t_texto;
		           var linha_txt : string);

procedure copia_int_txt (var intermed  : t_arquivo_int;
                         var programa  : t_texto;
                         var linha_int : t_linha_int;
                         var num_linha : longint;
                         lin_inicial,
                         lin_final     : longint);

procedure fecha_texto (var texto : t_texto);

procedure fecha_intermed (var intermed : t_arquivo_int);

procedure apaga_intermed (var intermed : t_arquivo_int);

implementation

{
------------------------------------------------------------------------
}
procedure cria_texto (var texto  : t_texto;
                      nome_texto : string);
{
Descricao   : Cria um arquivo texto
Parametros  : diagrama - identificador do arquivo texto
              nome_diagrama - nome do arquivo texto
Retorno     : -
Observacoes : -
}
var
   cod_erro_io : integer;

begin
   if (nome_texto = STR_NULA) then begin
      erro (1);
   end; {if}
   assign (texto, nome_texto);
{$I-}
   rewrite (texto);
{$I+}
   cod_erro_io := ioresult;
   if (cod_erro_io <> 0) then begin
      erro (cod_erro_io);
   end; {if}
end; {cria_texto}
{
------------------------------------------------------------------------
}
procedure cria_intermed (var intermed  : t_arquivo_int;
                         nome_intermed : string);
{
Descricao   : Cria um arquivo intermediario
Parametros  : intermed - identificador do arquivo intermediario
              nome_intermed - nome do arquivo intermediario
Retorno     : -
Observacoes : -
}
var
   cod_erro_io : integer;

begin
   if (nome_intermed = STR_NULA) then begin
      erro (1);
   end; {if}
   assign (intermed, nome_intermed);
{$I-}
   rewrite (intermed);
{$I+}
   cod_erro_io := ioresult;
   if (cod_erro_io <> 0) then begin
      erro (cod_erro_io);
   end; {if}
end; {cria_intermed}
{
------------------------------------------------------------------------
}
procedure abre_texto (var texto  : t_texto;
                      nome_texto : string);
{
Descricao   : Abre um arquivo texto
Parametros  : texto - identificador do arquivo texto
              nome_texto - nome do arquivo texto
Retorno     : -
Observacoes : -
}
var
   cod_erro_io : integer;

begin
   if (nome_texto = STR_NULA) then begin
      erro (1);
   end; {if}
   assign (texto, nome_texto);
{$I-}
   reset (texto);
{$I+}
   cod_erro_io := ioresult;
   if (cod_erro_io <> 0) then begin
      erro (cod_erro_io);
   end; {if}
end; {abre_texto}
{
------------------------------------------------------------------------
}
procedure abre_intermed (var intermed  : t_arquivo_int;
                         nome_intermed : string);
{
Descricao   : Abre um arquivo intermediario
Parametros  : intermed - identificador do arquivo intermediario
              nome_intermed - nome do arquivo intermediario
Retorno     : -
Observacoes : -
}
var
   cod_erro_io : integer;

begin
   if (nome_intermed = STR_NULA) then begin
      erro (1);
   end; {if}
   assign (intermed, nome_intermed);
{$I-}
   reset (intermed);
{$I+}
   cod_erro_io := ioresult;
   if (cod_erro_io <> 0) then begin
      erro (cod_erro_io);
   end; {if}
end; {abre_intermed}
{
------------------------------------------------------------------------
}
procedure le_linha_txt (var texto     : t_texto;
                        var linha_txt : string);
{
Descricao   : Le uma linha de um arquivo texto
Parametros  : texto - identificador do arquivo texto
              linha_txt - linha do arquivo texto
Retorno     : -
Observacoes : -
}
var
   ind1        : byte;
   cod_erro_io : integer;
   linha_leit  : string;

begin
{$I-}
   readln (texto, linha_leit);
{$I+}
   cod_erro_io := ioresult;
   if (cod_erro_io = 0) then begin
      linha_txt := STR_NULA;
      for ind1 := 1 to length (linha_leit) do begin
         if (not (linha_leit [ind1] in [FF])) then begin
            linha_txt := linha_txt + linha_leit [ind1];
         end; {if}
      end; {for}
      end
   else begin
      erro (cod_erro_io);
   end; {if}
end; {le_linha_txt}
{
------------------------------------------------------------------------
}
procedure le_linha_int (var intermed  : t_arquivo_int;
		        var linha_int : t_linha_int;
                        var num_linha : longint);
{
Descricao   : Le uma linha de um arquivo intermediario
Parametros  : intermed - identificador do arquivo intermediario
              linha_int - linha do arquivo intermediario
              num_linha - numero da linha
Retorno     : -
Observacoes : -
}
var
   cod_erro_io : integer;

begin
{$I-}
   seek (intermed, num_linha);
{$I+}
   cod_erro_io := ioresult;
   if (cod_erro_io = 0) then begin
      read (intermed, linha_int);
      inc (num_linha);
      end
   else begin
      erro (cod_erro_io);
   end; {if}
end; {le_linha_int}
{
------------------------------------------------------------------------
}
procedure grava_linha_int (var intermed  : t_arquivo_int;
		           var linha_int : t_linha_int;
                           var num_linha : longint);
{
Descricao   : Grava uma linha em um arquivo intermediario
Parametros  : intermed - identificador do arquivo intermediario
              linha_int - linha do arquivo intermediario
              num_linha - numero da linha
Retorno     : -
Observacoes : -
}
var
   cod_erro_io : integer;
   linha_leit  : string;

begin
{$I-}
   seek (intermed, num_linha);
{$I+}
   cod_erro_io := ioresult;
   if (cod_erro_io = 0) then begin
      write (intermed, linha_int);
      inc (num_linha);
      end
   else begin
      erro (cod_erro_io);
   end; {if}
end; {grava_linha_int}
{
------------------------------------------------------------------------
}
procedure grava_linha_txt (var texto     : t_texto;
		           var linha_txt : string);
{
Descricao   : Grava uma linha em um arquivo texto
Parametros  : intermed - identificador do arquivo texto
              linha_int - linha do arquivo texto
Retorno     : -
Observacoes : -
}
var
   cod_erro_io : integer;
   linha_leit  : string;

begin
{$I-}
   writeln (texto, linha_txt);
{$I+}
   cod_erro_io := ioresult;
   if (cod_erro_io <> 0) then begin
      erro (cod_erro_io);
   end; {if}
end; {grava_linha_txt}
{
------------------------------------------------------------------------
}
procedure copia_int_txt (var intermed  : t_arquivo_int;
                         var programa  : t_texto;
                         var linha_int : t_linha_int;
                         var num_linha : longint;
                         lin_inicial,
                         lin_final     : longint);
{
Descricao   : Copia linhas do arquivo intermediario para o programa
Parametros  : intermed - identificador do arquivo intermediario
              programa - identificador do programa
              linha_int - ultima linha lida do arquivo intermediario
              num_linha - numero da linha
              lin_inicial - linha inicial da copia
              lin_final - linha final da copia
Retorno     : -
Observacoes : -
}
var
   num_sequencia : longint;
   linha_txt     : string;

begin
   num_sequencia := 1;
   num_linha     := lin_inicial;
   while (not (eof (intermed))) and (num_linha <= lin_final) do begin
      le_linha_int (intermed, linha_int, num_linha);
      linha_txt := int_str (num_sequencia * 100, 6) + BRANCO +
                   copy (linha_int, 7, length (linha_int));
      grava_linha_txt (programa, linha_txt);
      inc (num_sequencia);
   end; {while}
end; {copia_int_txt}
{
------------------------------------------------------------------------
}
procedure fecha_texto (var texto : t_texto);
{
Descricao   : Fecha um arquivo texto
Parametros  : texto - identificador do arquivo texto
Retorno     : -
Observacoes : -
}
var
   cod_erro_io : integer;

begin
{$I-}
   close (texto);
{$I+}
   cod_erro_io := ioresult;
   if (cod_erro_io <> 0) then begin
      erro (cod_erro_io);
   end; {if}
end; {fecha_texto}
{
------------------------------------------------------------------------
}
procedure fecha_intermed (var intermed : t_arquivo_int);
{
Descricao   : Fecha um arquivo intermediario
Parametros  : intermed - identificador do arquivo intermediario
Retorno     : -
Observacoes : -
}
var
   cod_erro_io : integer;

begin
{$I-}
   close (intermed);
{$I+}
   cod_erro_io := ioresult;
   if (cod_erro_io <> 0) then begin
      erro (cod_erro_io);
   end; {if}
end; {fecha_intermed}
{
------------------------------------------------------------------------
}
procedure apaga_intermed (var intermed : t_arquivo_int);
{
Descricao   : Apaga um arquivo intermediario
Parametros  : intermed - identificador do arquivo intermediario
Retorno     : -
Observacoes : -
}
var
   cod_erro_io : integer;

begin
{$I-}
   erase (intermed);
{$I+}
   cod_erro_io := ioresult;
   if (cod_erro_io <> 0) then begin
      erro (cod_erro_io);
   end; {if}
end; {apaga_intermed}
{
------------------------------------------------------------------------
}
begin
end.
