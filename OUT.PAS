program out;
uses crt;

type
   linha = string [80];
   arquivo = file of linha;

var
   num_registro : longint;
   linha_fonte : linha;
   fonte : arquivo;
   saida : text;

begin
   assign (saida, '');
   rewrite (saida);
   assign (fonte, paramstr (1) + '.int');
   reset (fonte);
   num_registro := 1;
   while (not (eof(fonte))) do begin
      seek (fonte, num_registro);
      read (fonte, linha_fonte);
      writeln (saida, num_registro:5, linha_fonte);
      inc (num_registro);
   end; {while}
   close (fonte);
   close (saida);
end.