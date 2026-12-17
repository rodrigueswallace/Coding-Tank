# Coding Tank

Fechamento de um lote de compensação de cartões com COBOL, JCL e o simulador local do curso. O job ordena, valida, calcula as taxas e gera o relatório de liquidação.

A `main` registra os fontes originais do `tank`. Esta branch integra a entrega mais recente da parte 3 e ajusta a validação e o cálculo. Os dados de teste fictícios são carregados pelo CTBCARGA. O catálogo gerado, os executáveis e o spool são recriados localmente.

## Executar no simulador

1. Abra a pasta do projeto no VS Code com o GnuCOBOL disponível no terminal (`cobc -V`).
2. Em um catálogo novo, execute `jcl/CTBALOC.jcl`. No Windows, abra o JCL e use **Ctrl + Shift + B**, ou use `.\SUBMIT.bat .\jcl\CTBALOC.jcl`.
3. Copie os três fontes de `cobol` para `catalogo/ALUNO.CTB.COBOL` e os quatro copybooks para `catalogo/ALUNO.CTB.COPY`. Se o usuário do simulador for diferente de ALUNO, ajuste o prefixo das bibliotecas.
4. Execute `jcl/CTBCARGA.jcl` para carregar os dados e `jcl/CTBGDG.jcl` uma vez para criar a base do relatório.
5. Execute `jcl/CTBCOMP.jcl` para cada programa. Ajuste `SET PGM` para CTBVALID, CTBVALOR ou CTBLIQUI e veja se a compilação e a edição de ligação terminam com RC 0.
6. Execute `jcl/CTBJOB.jcl`. Para o lote pequeno, use `SET LOTE=&SYSUID..CTB.LOTE.EXEMPLO`. Para o lote completo, use `SET LOTE=&SYSUID..CTB.LOTE`.

No lote completo, o resultado de referência é 118 transações, 113 aceitas e 5 rejeitadas. O job fica com RC 4 pelas rejeições e o STEP050 fecha com RC 0. Consulte os logs em `spool` e a última geração com `.\VER.bat "ALUNO.CTB.RELATO(0)"` no PowerShell.

## Validação e valores altos

O CTBVALID segue o item 4.3 do enunciado para cartão e data. O cartão exige 16 dígitos. A data deve ser numérica e diferente de zero.

O CTBVALOR usa `ON SIZE ERROR` no intercâmbio e na tarifa. Se o resultado arredondado superar a capacidade do campo, o programa informa o RRN no SYSOUT e retorna RC 16 antes de gravar o registro. O CTBJOB interrompe a execução antes do relatório. Os copybooks mantêm os tamanhos definidos pelo curso.

Para testar só a parte 3, execute `jcl/TESTVAL.jcl` após a carga e a compilação. Esse teste ordena os detalhes do lote exemplo diretamente e grava arquivos de teste separados. O fluxo completo continua no CTBJOB.
