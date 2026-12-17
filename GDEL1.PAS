{
------------------------------------------------------------------------
  Trabalho de Conclusao de Curso - Matematica Bacharelado Informatica

  Titulo : Geracao de Diagramas de Estrutura Logica - Uma ferramenta
           de suporte a documentacao de sistemas
  Aluno  : Ricardo da Silva Matos
  Orientador : Raul Fonseca Neto
------------------------------------------------------------------------
}

program gdel;

uses crt, tipos, suporte, arquivos, estrut, analise, altera,
     distrib, diagram;
{
  Modulos utilizados :

  tipos    - Definicao de Tipos e Variaveis Globais
  suporte  - Rotinas de Suporte
  arquivos - Rotinas de Entrada/Saida
  estrut   - Rotinas de Gerenciamento de Estruturas de Dados
  analise  - Rotinas de Analise do Codigo Fonte e Geracao da
             Estrutura Logica
  altera   - Rotinas de Alteracao do Codigo Fonte
  distrib  - Rotinas de Distribuicao Bidimensional
  diagram  - Rotinas de Geracao do Diagrama
}

var
   pos_horiz       : integer;
   nome_programa   : string;
   fonte,
   diagrama,
   programa        : t_texto;
   intermed        : t_arquivo_int;
   grafo_estrut    : t_grafo;
   lista_nivel,
   arvore_diag,
   arvore_proced   : t_lista_niv;

begin
   clrscr;
{
   Inicializacao
}
   writeln (saida, 'Trabalho de Conclusao de Curso - ',
            'Matematica Bacharelado Informatica - ICE/UFJF');
   writeln (saida);
   writeln (saida, 'Titulo  : Geracao de Diagramas de Estrutura Logica');
   writeln (saida, 'Aluno   : Ricardo da Silva Matos');
   writeln (saida, 'Orientador : Raul Fonseca Neto');
   writeln (saida);
   write (saida, 'Nome do programa : ');
   readln (entrada, nome_programa);
   writeln (saida);
{
   Analise do codigo fonte e geracao da estrutura logica
}
   abre_texto (fonte, nome_programa + '.COB');
   writeln (saida, 'Criando arquivo intermediario');
   cria_intermed (intermed, nome_programa + '.INT');
   writeln (saida, 'Analisando codigo fonte e gerando grafo de ',
            'estrutura logica');
   processa_fonte (fonte, intermed, grafo_estrut);
   fecha_texto (fonte);
   fecha_intermed (intermed);
   writeln (saida);
{
   Alteracao do codigo fonte
}
   writeln (saida, 'Gerando lista de procedimentos');
   gera_proced (grafo_estrut, arvore_proced);
lista_niveis (grafo_estrut, arvore_proced);
   writeln (saida, 'Gerando arvore de procedimentos');
   ordena_proced (grafo_estrut, arvore_proced);
lista_diagrama (grafo_estrut, arvore_proced);
   writeln (saida, 'Renomeando procedimentos');
   renomeia_proced (grafo_estrut, arvore_proced);
lista_diagrama (grafo_estrut, arvore_proced);
   writeln (saida, 'Criando programa');
   cria_texto (programa, nome_programa + '.PRG');
   abre_intermed (intermed, nome_programa + '.INT');
   gera_programa (programa, intermed, grafo_estrut, arvore_proced);
   fecha_texto (programa);
   fecha_intermed (intermed);
   writeln (saida, 'Apagando arquivo intermediario');
   apaga_intermed (intermed);
   writeln (saida);
{
   Distribuicao Bidimensional
}
   writeln (saida, 'Gerando lista de procedimentos por nivel');
   ordena_nivel (grafo_estrut, lista_nivel);
lista_niveis (grafo_estrut, lista_nivel);
   writeln (saida, 'Gerando arvore de diagrama');
   gera_arvore (grafo_estrut, lista_nivel, arvore_diag);
lista_diagrama (grafo_estrut, arvore_diag);
   writeln (saida);
{
   Geracao do Diagrama
}
   writeln (saida, 'Criando diagrama');
   pos_horiz := 0;
   calc_pos_diag (grafo_estrut, arvore_diag^.prox_elem_niv, pos_horiz);
lista_niveis (grafo_estrut, arvore_diag);
   cria_texto (diagrama, nome_programa + '.DGM');
   gera_diagrama (diagrama, grafo_estrut, arvore_diag);
   fecha_texto (diagrama);
   writeln (saida);

   writeln (saida, 'Fim de execucao');
   writeln (saida, FF);
   close (entrada);
   close (saida);
end.
