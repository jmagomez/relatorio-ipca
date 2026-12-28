# relatorio-ipca — briefing do projeto

Este repositório hospeda **dois produtos** que compartilham a camada `R/`:

| Produto | Arquivo | Periodicidade | Quem gera |
|---|---|---|---|
| **Relatório IPCA** | `relatorio_ipca.qmd` | mensal, sob demanda | `quarto render` |
| **Boletim Macro Semanal** | `boletim.qmd` | segunda-feira | time de agentes (`/gerar-boletim`) |

O Relatório IPCA é analítico e aprofundado: nível, ritmo, núcleo, difusão,
sazonalidade e decomposição por grupo. O Boletim Macro é um quadro-resumo
semanal de quatro indicadores, enviado por e-mail.

---

## Fontes

| Série | Código | Uso |
|---|---|---|
| IPCA — variação mensal | SGS 433 | ambos |
| Meta de inflação | SGS 13521 | relatório mensal |
| Câmbio R$/US$ (venda) | SGS 1 | boletim semanal |
| Selic meta | SGS 432 | boletim semanal |
| IBC-Br original | SGS 24363 | boletim semanal |
| IBC-Br com ajuste sazonal | SGS 24364 | boletim semanal |
| IPCA por grupo (variação e peso) | SIDRA 7060, variáveis 63 e 66 | relatório mensal |

Núcleos oficiais do BCB: catálogo em `R/nucleos.R`, o conjunto do **Estudo
Especial 102/2021** — médias aparadas com suavização (**4466**), exclusão EX0
(**11427**), exclusão EX3 (**27839**), dupla ponderação (**16122**) e percentil
55 (**28750**).

**Cuidado com 28751**: é o núcleo Ex-alimentação e energia (EX-FE), não o
percentil 55. A primeira versão deste catálogo trazia esse código como P55, e o
relatório teria publicado um gráfico rotulado "Percentil 55" com dados do
EX-FE. O par (código, nome) está fixado em `test-nucleos-oficiais.R`; confira no
SGS (Localizar séries → Por código) antes de alterar qualquer linha.

Além disso, `validar_serie_nucleo()` confere em tempo de execução as
propriedades estruturais (mensal, ±5% ao mês, ≥24 meses de sobreposição,
volatilidade menor que a do cheio, correlação positiva) antes de publicar; série
reprovada é descartada com aviso. Essa verificação protege contra série
**grosseiramente** trocada — nível em vez de variação, frequência errada — e
**não** contra troca entre dois núcleos do mesmo índice: o EX-FE passaria nas
cinco checagens. As duas camadas são necessárias. Nunca remova nenhuma delas,
nem publique um núcleo sem o código SGS no rótulo.

---

## Regime de metas — meta contínua

Desde **janeiro de 2025** a meta de inflação é **contínua**: centro de 3,00%
com tolerância de ±1,5 p.p., avaliada **mês a mês** sobre o IPCA acumulado em
doze meses. O descumprimento se caracteriza quando o índice fica fora do
intervalo por **seis meses consecutivos**, e então o presidente do BC envia
carta aberta ao Ministro da Fazenda.

Não descreva a meta como de ano-calendário, e não repita a formulação antiga
de "dois trimestres consecutivos" — ambas estavam no texto do relatório e
foram corrigidas.

---

## Convenções de cálculo (inegociáveis)

### IPCA
- Acumulado no ano e em 12 meses: **produtório composto**
  `(prod(1 + x/100) - 1) * 100`, nunca soma simples de variações mensais.
- Trimestre anualizado: `(prod(1 + x/100)^4 - 1) * 100` sobre os três últimos
  meses. **Sem ajuste sazonal** — o rótulo do gráfico diz isso, e o texto
  precisa dizer também.

### IBC-Br
- `var_mes` → série **com ajuste sazonal** (24364), mês contra mês anterior.
- `var_ano` e `var_12m` → série **original** (24363), por **média de período**:
  média dos meses correspondentes contra a média dos mesmos meses do período
  anterior.

  Comparar nível contra nível em série sem ajuste sazonal é erro. Era o que a
  versão anterior fazia (nível de junho/2026 contra 31/dez/2025) e publicava
  +2,52% no ano quando o correto era +1,52%.

### Selic e câmbio
- Selic sempre em **pontos percentuais** (p.p.), nunca em pontos-base.
- Câmbio em **R$/US$**, com os dois cifrões, e valores com prefixo "R$ ".
- As variações partem da **data do dado** (`data_ref`), nunca da data do
  boletim: `alvos_comparacao()` em `R/gerar_resumo.R`. Quando o boletim roda
  antes da cotação do dia, as duas datas diferem.

### Geral
- Falha **por série**, nunca global. Uma fonte fora do ar não derruba o
  relatório: o indicador vira "indisponível nesta semana".
- Nenhum valor é estimado, interpolado ou arredondado além do que a fonte
  publica.
- Nenhuma data de referência fixa no código. `R/coleta_sgs.R` e
  `R/gerar_resumo.R` recebem a data por argumento de linha de comando.
- Nenhum caminho absoluto. `raiz_projeto()` localiza a raiz procurando
  `_quarto.yml`.

---

## Unidade do câmbio: R$/US$

O Pandoc lê o trecho entre dois `$` como fórmula matemática, e por isso
`R$/US$` era publicado como "R/US". `from: markdown-tex_math_dollars` desliga a
extensão e o cifrão fica sempre literal.

**O `_quarto.yml` não alcança o `boletim.qmd`.** Ele está fora de
`project: render:`, e o Quarto o renderiza como documento avulso. Até 28/12/2026
este arquivo dizia o contrário; a edição de 21/12 mostra o engano: figuras de
7 x 5 polegadas e "Índice" em vez das de 9 x 4,2 e do "Sumário" configurados lá.
Tudo que o boletim precisa vai no YAML dele, cujo modelo está em
`.claude/agents/redator.md`, ou em `R/graficos_boletim.R`. O CI renderiza o
boletim e confere as duas coisas.

A proteção vale para o corpo do texto, **não para dentro de uma opção de
chunk**: num `#| fig-cap` o cifrão sem escape volta a ser delimitador de
fórmula. Ali escreva `R\$/US\$`.

---

## Cache do Quarto

`execute: freeze: false` no `_quarto.yml`, deliberadamente.

Com `freeze: auto`, o Quarto só reexecuta um chunk quando o **código** muda.
Como a coleta consulta as APIs em tempo de execução, o código fica idêntico de
um mês para o outro e o chunk nunca reexecutava: o relatório publicava os dados
congelados da última edição do R. Não reative o freeze.

---

## Locale

Os workflows definem `LANG=C.UTF-8` e `LC_ALL=C.UTF-8`. Em locale C, o R lê os
fontes como latin1 e publica "inflação" como "infla....o", além de rotular os
eixos com meses em inglês. Os gráficos usam `rotulo_mes()` em vez de
`date_labels = "%b"` para não depender de locale nem no caso de o env sumir.

Em locale C, `source()` e o carregador do testthat interpretam o encoding dos
arquivos de forma **diferente**: o mesmo texto acentuado chega como bytes UTF-8
crus de um lado e como caractere de outro. Por isso o teste que fixa os nomes
das séries compara apenas o esqueleto ASCII — e por isso não se deve usar
escapes `\uXXXX` em teste que compare com literal vindo de `R/`.

---

## Boletim semanal: gráficos e corpo do e-mail

O boletim publicava quatro números numa tabela e **nenhum gráfico**, enquanto
`output/dados/` guardava 560 meses de IPCA (desde 1980), 283 de IBC-Br (desde
2003) e dois anos de Selic e câmbio diários. A série era coletada, versionada
e nunca desenhada.

As funções moram em `R/graficos_boletim.R`, **não no `boletim.qmd`**. O `.qmd`
é reescrito do zero toda segunda pelo agente redator: gráfico escrito lá
dentro dura uma semana.

### Meta contínua no boletim

O acumulado em doze meses não sai como número solto. `situacao_meta()` devolve
a posição dentro da banda, a folga até o teto e a contagem de meses
consecutivos fora — são seis que caracterizam descumprimento.

**A contagem do regime reinicia em jan/2025.** `avaliar_meta_continua()` roda
o contador sobre a série inteira, que começa em dez/1980: aplicar a banda de
3,00% ± 1,5 a ela produz uma corrida de **208 meses** encerrada em mar/1998.
Mesmo dentro da janela de seis anos do gráfico o contador ainda acha 28 meses
(dez/2020 a mar/2023) e 13 meses (out/2024 a out/2025) — meses avaliados, na
época, contra metas de ano-calendário de outro centro (3,75% em 2021, 3,50%
em 2022, 3,25% em 2023). Sob o regime contínuo a maior corrida tem **10**
meses (jan a out/2025), e 12 dos 20 meses ficaram fora. Use
`sit$maior_sequencia_fora` e `sit$meses_fora_sob_regime`, nunca
`df_meta$meses_consecutivos_fora`, para falar do regime.

Pela mesma razão, `grafico_meta_continua()` desenha a faixa **e os pontos de
"fora da banda"** apenas a partir de jan/2025. Sombrear 3,00% ± 1,5 sobre 2022
afirmaria que aquele IPCA era avaliado contra uma meta que ainda não existia.

**A frase é uma só: `frase_meta(sit)`.** Havia duas redações do mesmo
parágrafo — uma montada por `corpo_email.R`, outra escrita à mão pelo redator
dentro do `.qmd` — e elas divergiram: com os mesmos dados o e-mail dizia "no
2º mês seguido dentro" enquanto o boletim publicava "Há 0 mês(es)
consecutivo(s) fora da banda", porque `sit$meses_consecutivos_fora` vale 0
justamente quando o índice está dentro. `frase_meta()` recebe o par de marcas
de ênfase (Markdown para o `.qmd`, `<strong>` para o e-mail) e devolve o mesmo
texto. Não parafraseie: imprima.

### Selic em degraus

`geom_step()`, nunca `geom_line()`. A meta só muda por decisão do Copom e fica
constante entre reuniões; reta inclinada desenha ajuste gradual inexistente e
sugere taxas intermediárias que nunca vigoraram.

### Corpo do e-mail

O workflow enviava como corpo o `boletim.html` inteiro: **1.859 KB, dos quais
5,9 KB são conteúdo** — o resto é tema Bootstrap, JS e fontes em base64. O
mesmo arquivo ia anexado, e o Gmail trunca corpo acima de ~102 KB.

`R/corpo_email.R` monta um corpo próprio de ~4,6 KB: tabela com estilo inline,
**sem `<svg>`, sem `<script>`, sem CSS externo, sem base64**. Gmail e Outlook
removem SVG inline — gráfico posto no corpo do e-mail simplesmente não
apareceria. Os gráficos ficam no `boletim.html` anexado e na página do GitHub
Pages, que abrem em navegador. O link do e-mail ia para o Connect Cloud, que
hospeda o relatório mensal, e não o boletim.

Medido no envio real: o e-mail completo caiu de **4,38 MB para 3,03 MB**. O
corpo caiu de ~1,82 MB (truncado pelo Gmail) para 4,6 KB; o anexo subiu 22%,
porque agora carrega os quatro gráficos.

O HTML é escrito direto, sem passar pelo Pandoc, o que elimina de vez o risco
de `R$/US$` virar fórmula matemática.

---

## Workflows

| arquivo | o que faz | quando roda | escreve no repo |
|---|---|---|---|
| `ci.yml` | render do relatório e do boletim | push, pull request | não (`contents: read`) |
| `boletim-semanal.yml` | gera o boletim e envia o e-mail com o HTML anexo | `0 10 * * 1` (07h BRT de segunda); manual | **sim** |
| `sincronizar-convencoes.yml` | traz o `CONVENCOES-COMUNS.md` canônico | `17 8 * * 1`; manual | **sim** (via PR) |

O relatório mensal do IPCA não tem workflow: ele é publicado no Posit Connect
Cloud a partir do `relatorio_ipca.qmd`. Só o boletim semanal é automático.

### Instalação de pacotes R nos workflows

Os dois workflows instalam pacotes com o **mesmo** script,
`Rscript R/instalar_pacotes.R`, precedido de um passo `apt-get` com as
bibliotecas de sistema de compilação (libpng, freetype, fontconfig, harfbuzz,
fribidi, curl, ssl, xml2). Não volte a escrever a lista de pacotes inline num
`Rscript -e`: eram duas cópias, e qualquer ajuste teria de ser feito duas vezes.

Por que o script é como é — **run #45, segunda 30/11/2026, boletim não saiu**:

1. O CRAN publicou o `ggiraph` 0.9.8 entre sábado e segunda. O RSPM ainda só
   tinha o binário 0.9.7.
2. Com RSPM e CRAN nos `repos`, `install.packages()` escolhe a versão **mais
   nova** e foi buscar o 0.9.8 em **código-fonte** no CRAN.
3. A compilação morreu em `png.h: No such file or directory`: a imagem
   `ubuntu-26.04` (para onde o `ubuntu-latest` migrou) não traz
   `libpng-dev`.
4. O passo tratava **qualquer** pacote ausente como fatal, e o job parou antes
   de coletar um único dado — por causa de um pacote que o boletim **nem usa**
   (`ggiraph` só aparece em `R/graficos.R`, do relatório mensal).

Regras que saem disso:

- **Binário primeiro.** O script instala só do RSPM (`Sys.getenv("RSPM")`,
  definido pelo `setup-r`). O que não vier dali é tentado de novo com os
  repositórios padrão, em fonte. Um dia de atraso de versão não importa; uma
  edição perdida importa.
- **Opcional é opcional.** Pacote opcional ausente vira `::warning::` no
  resumo da execução, nunca falha. Hoje o único opcional é `ggiraph`. Antes de
  promover um pacote a obrigatório, confirme com `grep` que algum caminho do
  boletim depende dele.
- **Biblioteca de sistema nova:** se um pacote passar a precisar compilar com
  uma lib que não está no passo `apt-get`, acrescente-a nos **dois**
  workflows. O log mostra `fatal error: <cabeçalho>.h` — o pacote Ubuntu é
  quase sempre `lib<nome>-dev`.

### Rodar o boletim de novo depois de uma falha

Actions → **Boletim Macro Semanal** → *Run workflow*. `data_ref` vazio usa a
data de hoje. O publicador só commita com `logs/revisao.md` aprovado, e só um
commit novo dispara o e-mail — então reexecutar é seguro: se nada mudou, nada
é enviado além do e-mail de status.

**Execução sem boletim novo é falha.** Em 26/10 e 14/12/2026 (runs #40 e #48) o
time parou antes do commit, o passo Push registrou "Nenhum commit novo" e o job
terminou verde: duas edições perdidas com e-mail de status "success". O passo
"Falha se o boletim não saiu" encerra o job em vermelho e leva ao e-mail o
parecer do revisor e o `logs/erros.md`, quando existirem. As causas:

- **#48 (14/12):** o câmbio era de 14/12 e os doze meses contavam de 15/12/2025,
  a data do boletim. O revisor reprovou, com razão (+6,97% contra +6,80%).
- **#40 (26/10):** o dólar subiu 9,2% num pregão (5,0377 para 5,5007) e o time
  parou por suspeitar do dado. O valor era o oficial e os dias seguintes o
  confirmaram. A regra para esse caso está em `.claude/commands/gerar-boletim.md`.

Consequência: rodar de
novo uma edição já publicada também pode terminar em falha, se nada mudar.

## Estrutura

```
R/
  coleta.R        coleta do relatório mensal (rbcb + sidrar)
  coleta_sgs.R    coleta do boletim semanal (catálogo de séries SGS);
                  casa de raiz_projeto()
  tratamento.R    funções puras: acumulados, anualizado, difusão,
                  média aparada, variação por média de período, meta contínua
  nucleos.R       núcleo e difusão do SIDRA; núcleos oficiais do SGS com
                  verificação de identidade em tempo de execução
  gerar_resumo.R  monta output/dados/resumo.csv (4 indicadores)
  graficos.R      ggplot2 + camada interativa opcional (ggiraph)
  graficos_boletim.R  gráficos do boletim semanal, situacao_meta() e
                  frase_meta() — a frase da meta, usada pelo .qmd e pelo e-mail
  corpo_email.R   corpo leve do e-mail (~4,6 KB), executável por Rscript
  instalar_pacotes.R  instalação dos pacotes nos dois workflows: binário do
                  RSPM primeiro, fonte como reserva, opcional não derruba
tests/testthat/   testes das funções puras — rodam no CI antes do render
relatorio_ipca.qmd  relatório mensal
boletim.qmd         boletim semanal (regenerado pelo redator)
.claude/agents/     time de agentes do boletim semanal
```

---

## Ao mexer no código

- Todo defeito corrigido ganha um teste em `tests/testthat/` que nomeia o
  defeito. Rode com `cd tests && Rscript testthat.R`.
- `ggiraph` é opcional: `renderizar()` devolve o ggplot estático quando o
  pacote não está instalado. Não torne o render dependente dele — **nem a
  instalação**: no run #45 foi o passo de instalação, e não o render, que fez
  do opcional um ponto único de falha (ver "Instalação de pacotes R").
- `boletim.html` é versionado de propósito. O agente publicador o commita, e é
  esse commit que sinaliza "há boletim novo" para o workflow disparar o e-mail.
  Desversioná-lo faria o envio parar em silêncio.
- **Não há Python neste repositório.** Havia um hook `PostToolUse` em
  `.claude/settings.json` que chamava `python -c` para anotar cada agente em
  `logs/execucao.jsonl`. O arquivo parou de receber entradas em jul/2026, ficou
  com 36 linhas malformadas (alguém gravou um JSON multilinha num `.jsonl`) e
  nenhum código jamais o leu. Foi removido com o log. Se um dia a trilha de
  execução voltar a fazer falta, ela deve ser escrita em R, como o resto.

## Convenções comuns a todos os pipelines

@CONVENCOES-COMUNS.md

Esse arquivo é uma cópia sincronizada de
https://github.com/jmagomez/convencoes-claude. Não edite a cópia daqui: a
próxima sincronização a sobrescreve sem avisar. Mude a fonte, e o workflow
"Sincronizar convenções" traz a mudança de volta.
