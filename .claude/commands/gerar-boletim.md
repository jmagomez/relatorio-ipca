---
description: Roda o time completo para gerar o boletim macro
---

Coordene o time para gerar o Boletim Macro Semanal com
data de referência `$ARGUMENTS` (use hoje se vazio).

1. Invoque pesquisador-dados — confira CSVs em output/dados/
2. Invoque analista — confira resumo.csv com 4 linhas
3. Invoque redator passando a data $ARGUMENTS
4. Invoque revisor — leia logs/revisao.md
5. Se "ok" → invoque publicador
   Se não → volte ao redator com correções (máx 2 ciclos)
6. Mostre boletim.html, hash do commit e revisao.md final

Salto grande numa série oficial não é falha. Recolete a série uma
vez com `R/coleta_sgs.R`:
- mesmo valor nas duas coletas → siga e publique o dado como a fonte
  o divulgou, sem alterar, sem explicar a causa no texto, e registre
  o salto na sua mensagem final;
- valores diferentes → apague o CSV dessa série em output/dados/. O
  resumo grava NA e o indicador sai como indisponível. Os demais
  seguem.

Pare em qualquer outra falha. Nunca publique sem "ok".