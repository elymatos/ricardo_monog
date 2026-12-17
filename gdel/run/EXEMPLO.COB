       IDENTIFICATION DIVISION.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       A-CONTROLADOR-GERAL.
           PERFORM B1-INICIO-PROCESSAMENTO
           IF CONDICAO1
              PERFORM B2-CORPO-PROCESSAMENTO
                      UNTIL ITERACAO1
           .
           PERFORM B4-FINAL-PROCESSAMENTO
           PERFORM B3-ACESSA-SELETOR
           .
       B3-ACESSA-SELETOR.
           CALL "SELETOR"
           .
       C31-FECHA-ARQUIVOS.
           CLOSE ARQUIVO
           .
       C15-ABRE-ARQUIVOS.
           OPEN ARQUIVO
           .
       B4-FINAL-PROCESSAMENTO.
           PERFORM C31-FECHA-ARQUIVOS
           .
       B2-CORPO-PROCESSAMENTO.
           PERFORM C21-ACEITA-PARAMETROS
           IF CONDICAO3
              PERFORM C22-CRIA-RELATORIO
              PERFORM C25-PROCESSA-COPIAS
                      UNTIL ITERACAO2
              PERFORM C24-FINALIZA-COPIAS
           .
       D239-PROCESSA-CHAVE.
           PERFORM E2311-FORMATA
           PERFORM E2312-IMPRIME
           PERFORM E2313-LE-ARQUIVO-SEQ
                   UNTIL ITERACAO4
           .
       B1-INICIO-PROCESSAMENTO.
           PERFORM C15-ABRE-ARQUIVOS
           IF CONDICAO2
              PERFORM C13-ACEITA-VALOR
              IF CONDICAO7
                 PERFORM C14-CARREGA-TABELAS
              ELSE
                 PERFORM C11-CRIA-TABELAS
                 PERFORM C12-INICIALIZA-TABELAS
           ELSE
              PERFORM C16-TRATA-ERRO
           .
       C12-INICIALIZA-TABELAS.
           MOVE 1
                TO IND-TABELA
           .
       C13-ACEITA-VALOR.
           ACCEPT VALOR
           .
       C14-CARREGA-TABELAS.
           READ ARQUIVO
           .
       C21-ACEITA-PARAMETROS.
           PERFORM D211-ACEITA-LIMITES
           IF CONDICAO4
              PERFORM D212-ACEITA-CARACTERISTICAS.
           .
       C25-PROCESSA-COPIAS.
           PERFORM E2111-START-READ-ARQUIVO
           PERFORM D239-PROCESSA-CHAVE
                   UNTIL ITERACAO3
           .
       C24-FINALIZA-COPIAS.
           PERFORM D241-FECHA-RELATORIO
           IF CONDICAO5
              PERFORM F23121-IMPRIME-RODAPE
              PERFORM F23122-IMPRIME-CABEC
           .
       C41-SOMA-VALORES.
           ADD VALOR1 VALOR2 GIVING VALOR3
           .
       E2111-START-READ-ARQUIVO.
           START ARQUIVO
           READ ARQUIVO
           .
       D211-ACEITA-LIMITES.
           PERFORM E2111-START-READ-ARQUIVO
                   UNTIL ITERACAO5
           .
       D212-ACEITA-CARACTERISTICAS.
           ACCEPT NUM-LINHAS-PAGINA
           ACCEPT PAGINA-INICIAL
           .
       C22-CRIA-RELATORIO.
           OPEN OUTPUT RELATORIO
           .
       F23121-IMPRIME-RODAPE.
           WRITE LINHA FROM RODAPE
           .
       E2312-IMPRIME.
           IF CONDICAO6
              PERFORM F23121-IMPRIME-RODAPE
              PERFORM F23122-IMPRIME-CABEC
           .
       D241-FECHA-RELATORIO.
           CLOSE RELATORIO
           .
       E2311-FORMATA.
           PERFORM D241-FECHA-RELATORIO
           .
       E2313-LE-ARQUIVO-SEQ.
           READ ARQUIVO
           .
       F23122-IMPRIME-CABEC.
           WRITE LINHA FROM CABEC
           .
       C11-CRIA-TABELAS.
           MOVE ZEROS TO TABELA
           .
       C16-TRATA-ERRO.
           DISPLAY "ERRO"
           STOP RUN
           .
