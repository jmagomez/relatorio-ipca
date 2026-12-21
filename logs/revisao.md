ok

Referência do boletim: 2026-12-21. Nenhuma correção obrigatória. O parecer se baseia na leitura do código e dos CSVs, com contas refeitas à mão. O boletim não foi renderizado nem o R executado.

Números (recalculados das séries em output/dados/ e comparados com resumo.csv)
- IPCA 11/2026: mês 0,36; ano 4,47; 12 meses 4,82 (produtório composto sobre ipca.csv). Confere.
- Câmbio 21/12/2026: 5,6759, publicado como 5,68; mês -3,62 (base 19/11/2026, 5,8889); ano 3,15 (base 31/12/2025, 5,5024); 12 meses 2,90 (base 19/12/2025, 5,5160). Confere.
- Selic 21/12/2026: 13,75; mês 0,00 (21/11/2026); ano -1,25 (31/12/2025: 15,00); 12 meses -1,25 (21/12/2025: 15,00). Confere.
- IBC-Br 10/2026: nível original 109,21 (SGS 24363); mês 0,12 (SGS 24364: 109,94936 contra 109,81718); ano 1,19 e 12 meses 1,31 por média de período sobre a série original. Confere.
- Datas de referência iguais às do resumo.csv. No .qmd, os valores dos indicadores vêm de resumo.csv e a situação da meta vem de frase_meta(sit); não há valor de indicador digitado à mão.

Meta contínua (saída esperada de frase_meta, deduzida do código)
- 4,82% em 11/2026, acima do teto de 4,50%, 3º mês consecutivo (09 a 11/2026; 08/2026 estava dentro, em 4,22%).
- Desde jan/2025: 15 dos 23 meses fora da banda, sequência máxima de 10 (jan a out/2025).
- Texto do regime correto: 3,00% com ±1,5 p.p., mês a mês sobre 12 meses, seis meses consecutivos. O boletim.qmd imprime a frase sem paráfrase.

Demais itens da lista
- Selic em p.p. no texto e no quadro; nenhuma menção a pontos-base.
- Câmbio escrito como R\$/US\$ no texto, no quadro e no fig-cap; valores com prefixo "R$ ".
- IBC-Br identifica as séries 24363 e 24364 no quadro e no texto.
- fmt(), fmt_data() e fmt_data_dia() trocam NA por "indicador indisponível nesta semana". Não há NA no resumo.csv desta edição.
- Coerência: nenhuma palavra de alta ou queda contradiz o sinal dos valores.
- Estilo e tom: não encontrei expressões vetadas na seção 7 do CONVENCOES-COMUNS.md, previsão nem recomendação.
- _quarto.yml mantém `from: markdown-tex_math_dollars` (linha 15); o YAML do boletim.qmd não redeclara `from:`.

Não conferido
- HTML publicado: exibição de "R$/US$" e "R$ ", execução dos chunks e aparência dos quatro gráficos.
- Correspondência dos CSVs com o SGS na origem (sem acesso à fonte nesta revisão).
- Corpo do e-mail (R/corpo_email.R) e testes em tests/testthat/.

Observações, sem exigir correção
1. R/graficos_boletim.R, frase_meta(), ramo "fora": usa meses_consecutivos_fora, contado sobre a série inteira, sem reinício em jan/2025. O valor desta edição (3) está certo porque 08/2026 estava dentro da banda. Se uma sequência atravessar jan/2025, o número incluirá meses anteriores ao regime. Sugestão: contar a sequência corrente a partir de INICIO_META_CONTINUA e acrescentar um teste.
2. output/dados/cambio.csv tem saltos grandes de um pregão para o outro (05/10/2026: 5,2238 para 4,9859; 26/10/2026: 5,0377 para 5,5007). Nenhuma dessas datas é base das variações publicadas, mas elas aparecem no gráfico. Vale conferir no SGS 1 se houver dúvida.
