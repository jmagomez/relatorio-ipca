ok

Referência do boletim: 2026-12-07. Nenhuma correção necessária. Notas de conferência (não bloqueiam):

Números (recalculados a partir de output/dados/*.csv, independentes do resumo.csv)
- IPCA out/2026: mês 0,14; ano 4,10; 12 meses 4,63 (produtório composto das variações mensais de ipca.csv). Confere.
- IBC-Br set/2026: nível original 109,43 (ibcbr.csv, SGS 24363); var_mes -0,25 (ibcbr_sa.csv, SGS 24364: 109,77734 contra 110,04903); var_ano 1,39 e var_12m 1,43 por média de período sobre a série original. Confere.
- Câmbio 07/12/2026: R$ 5,67; mês 3,08 (contra 06/11, último dia útil antes de 07/11); ano 3,06; 12 meses 6,18 (contra 05/12/2025). Confere.
- Selic 07/12/2026: 13,75; mês 0,00; ano -1,25; 12 meses -1,25 (15,00 em 31/12/2025 e 07/12/2025). Confere.
- Todo valor do texto e do quadro sai de resumo.csv, de constantes de R/graficos_boletim.R (META_CENTRO, META_BANDA, MESES_PARA_DESCUMPRIMENTO) ou de frase_meta(sit). Nenhum número digitado à mão.
- Datas por indicador: IPCA 10/2026, IBC-Br 09/2026, câmbio e Selic 07/12/2026, no quadro e no texto.

Meta contínua
- Texto: 3,00% com ±1,5 p.p., mês a mês sobre o acumulado em 12 meses, seis meses consecutivos fora. Sem "ano-calendário" nem "dois trimestres".
- Frase impressa por frase_meta(sit), sem paráfrase. boletim.qmd não usa df_meta$meses_consecutivos_fora.
- Com os dados atuais (4,63% em out/2026, acima do teto de 4,50%; ago/2026 em 4,22%, dentro), a corrida corrente é de 2 meses, inteira sob o regime contínuo.

Gráficos, unidades e YAML
- Gráficos vêm de grafico_meta_continua, grafico_cambio, grafico_selic (geom_step) e grafico_ibcbr, todos em R/graficos_boletim.R.
- Selic em p.p. no quadro e no texto. Câmbio como R$/US$ com prefixo "R$ ". O fig-cap do câmbio usa R\$/US\$ (aspas simples no YAML, barra preservada).
- YAML do boletim.qmd não redeclara from:. _quarto.yml mantém `from: markdown-tex_math_dollars` (linha 15).

IBC-Br: var_mes da série dessazonalizada (24364); var_ano e var_12m da original (24363); ambas identificadas no quadro e no texto.

Estilo e tom: nenhuma expressão proibida da seção 7 do CONVENCOES-COMUNS.md; descritivo, sem previsão e sem recomendação. NA vira "indicador indisponível nesta semana" via fmt() e fmt_data().

Observações, sem exigir correção
1. boletim.qmd, linha 18: `data_ref_boletim <- "2026-12-07"` está digitada no .qmd (e no subtítulo, linha 3). O CLAUDE.md proíbe data fixa em R/coleta_sgs.R e R/gerar_resumo.R, não no .qmd, que é reescrito toda semana. Vale ler a data do resumo ou de argumento se o redator passar a reaproveitar o arquivo.
2. R/graficos_boletim.R, frase_meta(), ramo "fora": usa s$meses_consecutivos_fora, que é o contador da série inteira, sem reinício em jan/2025. Hoje o valor (2) está correto. Se uma corrida fora da banda atravessar jan/2025, o número ficará inflado por meses anteriores ao regime. Convém trocá-lo por uma contagem reiniciada em INICIO_META_CONTINUA, com teste.
3. O boletim escreve R\$/US\$ também no corpo do texto. Funciona (o Pandoc trata \$ como cifrão literal), embora o CLAUDE.md diga que no corpo basta R$/US$.
