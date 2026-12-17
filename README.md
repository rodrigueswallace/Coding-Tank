# Coding Tank

Fechamento de um lote de compensação de cartões com COBOL, JCL e o simulador local do curso. O job ordena, valida, calcula as taxas e gera o relatório de liquidação.

A `main` registra os fontes originais em uso no `tank`. A pasta `cobol` contém os fontes que o catálogo local compilava, sem alterações no código. Os dados de teste fictícios são carregados pelo CTBCARGA. O catálogo gerado, os executáveis e o spool são recriados localmente.

## Executar no simulador

1. Abra a pasta do projeto no VS Code com o GnuCOBOL disponível no terminal (`cobc -V`).
2. Em um catálogo novo, execute `jcl/CTBALOC.jcl`. No Windows, abra o JCL e use **Ctrl + Shift + B**, ou use `.\SUBMIT.bat .\jcl\CTBALOC.jcl`.
3. Copie os três fontes de `cobol` para `catalogo/ALUNO.CTB.COBOL` e os quatro copybooks para `catalogo/ALUNO.CTB.COPY`. Se o usuário do simulador for diferente de ALUNO, ajuste o prefixo das bibliotecas.
4. Execute `jcl/CTBCARGA.jcl` para carregar os dados e `jcl/CTBGDG.jcl` uma vez para criar a base do relatório.
5. Execute `jcl/CTBCOMP.jcl` para cada programa. Ajuste `SET PGM` para CTBVALID, CTBVALOR ou CTBLIQUI e veja se a compilação e a edição de ligação terminam com RC 0.
6. Execute `jcl/CTBJOB.jcl`. Para o lote pequeno, use `SET LOTE=&SYSUID..CTB.LOTE.EXEMPLO`. Para o lote completo, use `SET LOTE=&SYSUID..CTB.LOTE`.

No lote completo, o resultado de referência é 118 transações, 113 aceitas e 5 rejeitadas. O job fica com RC 4 pelas rejeições e o STEP050 fecha com RC 0. Consulte os logs em `spool` e a última geração com `.\VER.bat "ALUNO.CTB.RELATO(0)"` no PowerShell.

A versão original tem restrições adicionais na validação de cartão e data e pode truncar taxas que ultrapassam a capacidade do campo. Consulte o histórico de correções ao usar lotes de borda.
