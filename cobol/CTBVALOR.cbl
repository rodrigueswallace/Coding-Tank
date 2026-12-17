      *================================================================*
      * PROGRAMA : CTBVALOR                                            *
      * PARTE 3  : INTERCAMBIO E TARIFA (STEP040)                      *
      * OBJETIVO : CARREGA A TABELA DE TAXAS EM MEMORIA, BUSCA A TAXA  *
      *            DE CADA TRANSACAO COM SEARCH ALL PELA BANDEIRA E    *
      *            PELO IRD E CALCULA O INTERCAMBIO E A TARIFA, COM    *
      *            ARREDONDAMENTO NA SEGUNDA CASA, TRANSACAO A         *
      *            TRANSACAO.                                          *
      * ENTRADAS : DD ORDENADA - CTBLOTE, FB 80 (SAIDA DO SORT)        *
      *            DD TAXAS    - CTBTAXA, FB 80, ORDENADA POR BANDEIRA *
      *                          E IRD                                 *
      * SAIDA    : DD VALORADA - CTBVAL, FB 100                        *
      * RETORNO  : 0 = OK, 8 = TRANSACAO SEM TAXA CADASTRADA,          *
      *            16 = ERRO DE ARQUIVO OU DE TABELA                   *
      *================================================================*
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTBVALOR.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ORDENADA   ASSIGN TO ORDENADA
                  FILE STATUS IS WS-FS-ORDENADA.
           SELECT TAXAS      ASSIGN TO TAXAS
                  FILE STATUS IS WS-FS-TAXAS.
           SELECT VALORADA   ASSIGN TO VALORADA
                  FILE STATUS IS WS-FS-VALORADA.

       DATA DIVISION.
       FILE SECTION.
       FD  ORDENADA
           RECORDING MODE IS F.
           COPY CTBLOTE.
       FD  TAXAS
           RECORDING MODE IS F.
           COPY CTBTAXA.
       FD  VALORADA
           RECORDING MODE IS F.
           COPY CTBVAL.

       WORKING-STORAGE SECTION.
       01  WS-FS-ORDENADA             PIC X(02).
           88  WS-FS-ORD-OK                     VALUE '00'.
           88  WS-FS-ORD-FIM                    VALUE '10'.
       01  WS-FS-TAXAS                PIC X(02).
           88  WS-FS-TAX-OK                     VALUE '00'.
           88  WS-FS-TAX-FIM                    VALUE '10'.
       01  WS-FS-VALORADA             PIC X(02).
           88  WS-FS-VAL-OK                     VALUE '00'.

       01  WS-FIM-ORDENADA            PIC X(01) VALUE 'N'.
           88  WS-ACABOU-ORDENADA               VALUE 'S'.
       01  WS-FIM-TAXAS               PIC X(01) VALUE 'N'.
           88  WS-ACABOU-TAXAS                  VALUE 'S'.

      *--- ESTRATEGIA (TABELA E CHAVE): GARANTE BUSCA BINARIA SEGURA --*
      * WS-CHAVE-ANTERIOR valida ordem crescente na carga para o      *
      * SEARCH ALL; WS-CHAVE-BUSCA padroniza a chave BANDEIRA+IRD.    *
      *----------------------------------------------------------------*
       01  WS-MAX-TAXAS               PIC 9(03) VALUE 50.
       01  WS-QTD-TAXAS               PIC 9(03) VALUE ZERO.
       01  WS-CHAVE-ANTERIOR          PIC X(03) VALUE LOW-VALUES.
       01  WS-CHAVE-BUSCA             PIC X(03) VALUE SPACES.

      *--- ESTRATEGIA (MEMORIA): LIMITE DINAMICO E INDICE FIXO --------*
      * DEPENDING ON WS-QTD-TAXAS evita varrer posicoes vazias;       *
      * ASCENDING KEY e IDX-TAXA atendem ao requisito do SEARCH ALL.   *
      *----------------------------------------------------------------*
       01  WS-TABELA-TAXAS.
           05  TB-ITEM OCCURS 1 TO 50 TIMES
                       DEPENDING ON WS-QTD-TAXAS
                       ASCENDING KEY IS TB-CHAVE
                       INDEXED BY IDX-TAXA.
               10  TB-CHAVE.
                   15  TB-BANDEIRA            PIC X(01).
                   15  TB-IRD                 PIC X(02).
               10  TB-TAXA-INTERCAMBIO        PIC 9(01)V9(04).
               10  TB-TARIFA-BANDEIRA         PIC 9(01)V9(04).

       01  WS-RC                      PIC 9(02)     VALUE ZERO.
       01  WS-QTD-LIDAS               PIC 9(07)     VALUE ZERO.
       01  WS-QTD-VALORADAS           PIC 9(07)     VALUE ZERO.
       01  WS-QTD-SEM-TAXA            PIC 9(07)     VALUE ZERO.
       01  WS-TOT-INTERCAMBIO         PIC 9(11)V99  VALUE ZERO.
       01  WS-TOT-TARIFA              PIC 9(11)V99  VALUE ZERO.

       01  WS-QTD-ED                  PIC ZZZ,ZZ9.
       01  WS-VALOR-ED                PIC Z,ZZZ,ZZZ,ZZ9.99.

       PROCEDURE DIVISION.
       0000-PRINCIPAL.
           PERFORM 1000-INICIAR THRU 1000-INICIAR-FIM
           PERFORM 2000-PROCESSAR THRU 2000-PROCESSAR-FIM
              UNTIL WS-ACABOU-ORDENADA
           PERFORM 9000-FINALIZAR THRU 9000-FINALIZAR-FIM
           STOP RUN.

       1000-INICIAR.
           OPEN INPUT TAXAS
           IF NOT WS-FS-TAX-OK
              DISPLAY 'CTBVALOR - ERRO NO OPEN DE TAXAS. FS='
                      WS-FS-TAXAS
              PERFORM 9900-ERRO
           END-IF
           OPEN INPUT ORDENADA
           IF NOT WS-FS-ORD-OK
              DISPLAY 'CTBVALOR - ERRO NO OPEN DE ORDENADA. FS='
                      WS-FS-ORDENADA
              PERFORM 9900-ERRO
           END-IF
           OPEN OUTPUT VALORADA
           IF NOT WS-FS-VAL-OK
              DISPLAY 'CTBVALOR - ERRO NO OPEN DE VALORADA. FS='
                      WS-FS-VALORADA
              PERFORM 9900-ERRO
           END-IF
           PERFORM 1100-CARREGAR-TAXAS THRU 1100-CARREGAR-TAXAS-FIM
           CLOSE TAXAS
           PERFORM 8000-LER-ORDENADA THRU 8000-LER-ORDENADA-FIM.
       1000-INICIAR-FIM.
           EXIT.

       1100-CARREGAR-TAXAS.
           PERFORM 8100-LER-TAXA THRU 8100-LER-TAXA-FIM
           PERFORM 1110-GUARDAR-TAXA THRU 1110-GUARDAR-TAXA-FIM
              UNTIL WS-ACABOU-TAXAS
           MOVE WS-QTD-TAXAS           TO WS-QTD-ED
           DISPLAY 'CTBVALOR - TAXAS CARREGADAS..: ' WS-QTD-ED.
       1100-CARREGAR-TAXAS-FIM.
           EXIT.

       1110-GUARDAR-TAXA.
           IF WS-QTD-TAXAS = WS-MAX-TAXAS
              DISPLAY 'CTBVALOR - TABELA DE TAXAS COM MAIS DE '
                      WS-MAX-TAXAS ' LINHAS'
              PERFORM 9900-ERRO
           END-IF
      *--- ESTRATEGIA (INTEGRIDADE DA CARGA): BLOQUEIA CHAVE FORA ---*
      * DE ORDEM ANTES DO SEARCH ALL E SINCRONIZA O INDICE COM O      *
      * TAMANHO REAL DA TABELA PARA EVITAR FALHA DE BUSCA OU S0C4.   *
      *----------------------------------------------------------------*
           IF REG-TAXA (1:3) NOT > WS-CHAVE-ANTERIOR
              DISPLAY 'CTBVALOR - TABELA DE TAXAS FORA DE ORDEM OU '
                      'DUPLICADA. CHAVE=' REG-TAXA (1:3)
              PERFORM 9900-ERRO
           END-IF
           MOVE REG-TAXA (1:3)         TO WS-CHAVE-ANTERIOR
           ADD 1                       TO WS-QTD-TAXAS
           SET IDX-TAXA                TO WS-QTD-TAXAS
           MOVE TX-BANDEIRA            TO TB-BANDEIRA (IDX-TAXA)
           MOVE TX-IRD                 TO TB-IRD (IDX-TAXA)
           MOVE TX-TAXA-INTERCAMBIO    TO TB-TAXA-INTERCAMBIO (IDX-TAXA)
           MOVE TX-TARIFA-BANDEIRA     TO TB-TARIFA-BANDEIRA (IDX-TAXA)
           PERFORM 8100-LER-TAXA THRU 8100-LER-TAXA-FIM.
       1110-GUARDAR-TAXA-FIM.
           EXIT.

       2000-PROCESSAR.
           ADD 1                       TO WS-QTD-LIDAS
      *--- ESTRATEGIA (RESILIENCIA E SEGURANCA): ISOLAMENTO DE ERRO ---*
      * DE PARAMETRIZACAO (RC 8) SEM GRAVAR EM VALORADA E SEM EXPOR   *
      * NUMERO DE CARTAO NO SYSOUT (PCI DSS); QUANDO ACHA, SEGUE PARA *
      * A VALORACAO QUE ALIMENTA A LIQUIDACAO (STEP050).               *
      *----------------------------------------------------------------*
           MOVE LT-BANDEIRA            TO WS-CHAVE-BUSCA (1:1)
           MOVE LT-IRD                 TO WS-CHAVE-BUSCA (2:2)
           IF WS-QTD-TAXAS = ZERO
              ADD 1                    TO WS-QTD-SEM-TAXA
              DISPLAY 'CTBVALOR - TRANSACAO SEM TAXA (TABELA VAZIA). '
                      'RRN=' LT-RRN
                      ' BANDEIRA=' LT-BANDEIRA
                      ' IRD=' LT-IRD
           ELSE
              SEARCH ALL TB-ITEM
                 AT END
                    ADD 1              TO WS-QTD-SEM-TAXA
                    DISPLAY 'CTBVALOR - TRANSACAO SEM TAXA. '
                            'RRN=' LT-RRN
                            ' BANDEIRA=' LT-BANDEIRA
                            ' IRD=' LT-IRD
                 WHEN TB-CHAVE (IDX-TAXA) = WS-CHAVE-BUSCA
                    PERFORM 2100-CALCULAR THRU 2100-CALCULAR-FIM
              END-SEARCH
           END-IF
           PERFORM 8000-LER-ORDENADA THRU 8000-LER-ORDENADA-FIM.
       2000-PROCESSAR-FIM.
           EXIT.

       2100-CALCULAR.
           MOVE SPACES                 TO REG-VALORADA
           MOVE LT-BANDEIRA            TO VL-BANDEIRA
           MOVE LT-RRN                 TO VL-RRN
           MOVE LT-NUM-CARTAO          TO VL-NUM-CARTAO
           MOVE LT-TIPO-TRANSACAO      TO VL-TIPO-TRANSACAO
           MOVE LT-DATA-COMPRA         TO VL-DATA-COMPRA
           MOVE LT-VALOR               TO VL-VALOR
           MOVE LT-IRD                 TO VL-IRD
           MOVE LT-ESTABELECIMENTO     TO VL-ESTABELECIMENTO
      *--- ESTRATEGIA (PRECISAO FINANCEIRA): ARREDONDAMENTO POR ITEM -*
      * SUBSTITUI O MOVE ZERO DO ESQUELETO E APLICA ROUNDED NA 2A CASA *
      * DECIMAL EM CADA TRANSACAO (VENDA OU ESTORNO), ENTREGANDO      *
      * VALORES CONSISTENTES PARA A QUEBRA POR BANDEIRA DO CTBLIQUI.   *
      *----------------------------------------------------------------*
           COMPUTE VL-INTERCAMBIO ROUNDED =
              (LT-VALOR * TB-TAXA-INTERCAMBIO (IDX-TAXA)) / 100
           COMPUTE VL-TARIFA ROUNDED =
              (LT-VALOR * TB-TARIFA-BANDEIRA (IDX-TAXA)) / 100
           WRITE REG-VALORADA
           IF NOT WS-FS-VAL-OK
              DISPLAY 'CTBVALOR - ERRO NO WRITE DE VALORADA. FS='
                      WS-FS-VALORADA
              PERFORM 9900-ERRO
           END-IF
           ADD 1                       TO WS-QTD-VALORADAS
           ADD VL-INTERCAMBIO          TO WS-TOT-INTERCAMBIO
           ADD VL-TARIFA               TO WS-TOT-TARIFA.
       2100-CALCULAR-FIM.
           EXIT.

       8000-LER-ORDENADA.
           READ ORDENADA
           EVALUATE TRUE
              WHEN WS-FS-ORD-OK
                 CONTINUE
              WHEN WS-FS-ORD-FIM
                 SET WS-ACABOU-ORDENADA TO TRUE
              WHEN OTHER
                 DISPLAY 'CTBVALOR - ERRO NO READ DE ORDENADA. FS='
                         WS-FS-ORDENADA
                 PERFORM 9900-ERRO
           END-EVALUATE.
       8000-LER-ORDENADA-FIM.
           EXIT.

       8100-LER-TAXA.
           READ TAXAS
           EVALUATE TRUE
              WHEN WS-FS-TAX-OK
                 CONTINUE
              WHEN WS-FS-TAX-FIM
                 SET WS-ACABOU-TAXAS   TO TRUE
              WHEN OTHER
                 DISPLAY 'CTBVALOR - ERRO NO READ DE TAXAS. FS='
                         WS-FS-TAXAS
                 PERFORM 9900-ERRO
           END-EVALUATE.
       8100-LER-TAXA-FIM.
           EXIT.

       9000-FINALIZAR.
           CLOSE ORDENADA VALORADA
           MOVE WS-QTD-LIDAS           TO WS-QTD-ED
           DISPLAY 'CTBVALOR - TRANSACOES LIDAS..: ' WS-QTD-ED
           MOVE WS-QTD-VALORADAS       TO WS-QTD-ED
           DISPLAY 'CTBVALOR - VALORADAS.........: ' WS-QTD-ED
           MOVE WS-QTD-SEM-TAXA        TO WS-QTD-ED
           DISPLAY 'CTBVALOR - SEM TAXA..........: ' WS-QTD-ED
           MOVE WS-TOT-INTERCAMBIO     TO WS-VALOR-ED
           DISPLAY 'CTBVALOR - SOMA INTERCAMBIO..: ' WS-VALOR-ED
           MOVE WS-TOT-TARIFA          TO WS-VALOR-ED
           DISPLAY 'CTBVALOR - SOMA TARIFA.......: ' WS-VALOR-ED
           IF WS-QTD-SEM-TAXA > ZERO
              MOVE 8                   TO WS-RC
           END-IF
           DISPLAY 'CTBVALOR - RC=' WS-RC
           MOVE WS-RC                  TO RETURN-CODE.
       9000-FINALIZAR-FIM.
           EXIT.

       9900-ERRO.
           DISPLAY 'CTBVALOR - PROCESSAMENTO INTERROMPIDO. RC=16'
           MOVE 16                     TO RETURN-CODE
           STOP RUN.
           