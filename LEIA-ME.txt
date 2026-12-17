CODING TANK COBOL - FECHAMENTO DO LOTE DE COMPENSACAO
====================================================

O que e: o ambiente local do curso (o mesmo simulador de JES/JCL, agora
com INCLUDE, OMIT e OUTFIL no SORT) e a base do desafio. Leia o
enunciado antes de comecar.

PASTAS
  copybooks  CTBLOTE  layout do lote de compensacao (header, detalhe e
                      trailer)
             CTBTAXA  layout da tabela de taxas de intercambio e tarifa
             CTBREJ   layout das rejeitadas (saida da validacao)
             CTBVAL   layout das transacoes valoradas
             NAO ALTERE OS COPYBOOKS: eles sao o contrato entre as partes.
  jcl        CTBALOC   aloca as bibliotecas e os arquivos (uma vez)
             CTBCARGA  carrega o lote do dia, um lote pequeno para testes e a
                       tabela de taxas (pode ser submetido de novo para
                       restaurar os arquivos)
             CTBCOMP   compila um programa (troque o SET PGM=)
             CTBJOB    esqueleto do job do desafio (a parte 2 completa)
  cobol      esqueletos dos programas CTBVALID, CTBVALOR e CTBLIQUI, com
             arquivos, FILE STATUS, leitura, gravacao e SYSOUT prontos.
             O grupo completa os trechos marcados com COMPLETAR.

INSTALACAO (ENCONTRO 1)
1. Descompacte a pasta em C:\codingtank (caminho curto, sem acentos) e
   abra no VS Code: File > Open Folder > C:\codingtank.
2. Submeta jcl\CTBALOC.jcl (Ctrl+Shift+B com o arquivo aberto). RC 0.
3. Copie os arquivos da pasta copybooks para catalogo\ALUNO.CTB.COPY, os
   da pasta cobol para catalogo\ALUNO.CTB.COBOL e os da pasta jcl para
   catalogo\ALUNO.CTB.JCL (arraste os arquivos no VS Code). Se voce mudou
   o usuario no config.txt, troque ALUNO pelo seu.
4. Submeta o CTBCARGA. RC 0, com tres steps.
5. Confira os dados:
      VER ALUNO.CTB.LOTE           (120 registros: header, 118 detalhes
                                    e trailer)
      VER ALUNO.CTB.LOTE.EXEMPLO   (12 registros: lote pequeno para testes)
      VER ALUNO.CTB.TAXAS          (8 linhas)

DURANTE O DESAFIO
- Cada programa e compilado com o CTBCOMP, trocando o SET PGM=. Com
  COBOL e LKED em 0 ou 4, o programa foi gerado.
- O CTBJOB so roda de ponta a ponta depois que a parte 2 completar os
  DDs. Ate la, cada parte testa o proprio programa com um job pequeno e
  um arquivo de teste montado nos layouts dos copybooks.
- Para rodar o job com outro lote, troque so a linha SET LOTE= do CTBJOB.
- O SYSOUT de cada step e o relatorio ficam em spool\CTBJOB_<numero>.
  Para ver um arquivo registro por registro: VER <nome do dataset>.
- Campo numerico com brancos ou letras derruba o programa com abend S0C7,
  como no mainframe. Teste o conteudo antes de fazer conta com ele.

O QUE O SIMULADOR FAZ NO SORT
SORT FIELDS com CH e ZD (A ou D), INCLUDE COND= e OMIT COND= com
EQ, NE, GT, GE, LT, LE, AND e OR, e OUTFIL FNAMES= com INCLUDE=, OMIT= ou
SAVE. Constantes C'...', X'...' e numeros (para ZD). O SORTOUT continua
recebendo todos os registros quando existe no step. Mensagens SIM sao do
simulador e nao existem no z/OS.

MAC E LINUX
1. Instale o PowerShell 7 e o GnuCOBOL:
   Mac:   brew install powershell gnucobol
   Linux: o pacote gnucobol da distribuicao e o PowerShell 7 (pwsh)
2. O Ctrl+Shift+B funciona igual (no Mac, Cmd+Shift+B).
   No terminal: sh SUBMIT.sh jcl/CTBALOC.jcl  e  sh VER.sh ALUNO.CTB.LOTE

O QUE FUNCIONA
JOB, EXEC PGM=, EXEC IGYWCL (compilacao), DD, SET, IF/THEN/ELSE/ENDIF,
COND, IEFBR14, IEBGENER, SORT, IDCAMS (DEFINE GDG, DELETE, REPRO, PRINT,
LISTCAT, SET MAXCC), GDG com (+1)/(0)/(-1) e programas COBOL.
Db2 (IKJEFT01) e TSO nao existem neste ambiente.
