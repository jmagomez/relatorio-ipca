# Instala os pacotes R do projeto. Fonte única para os dois workflows
# (ci.yml e boletim-semanal.yml), que antes repetiam a mesma linha de
# Rscript -e cada um.
#
#   Rscript R/instalar_pacotes.R
#
# Por que este arquivo existe — run #45 do Boletim Macro Semanal (30/11/2026)
# ---------------------------------------------------------------------------
# O CRAN publicou o ggiraph 0.9.8 entre sábado e segunda. O Posit Package
# Manager (RSPM), que serve binários, ainda tinha só o 0.9.7 compilado. Com os
# dois repositórios ativos, install.packages() escolhe a versão MAIS NOVA, e
# foi buscar o 0.9.8 em código-fonte no CRAN. A compilação morreu em
# `png.h: No such file or directory` — a imagem ubuntu-26.04 não traz
# libpng-dev — e o passo de instalação, que tratava qualquer ausência como
# fatal, derrubou o boletim da semana.
#
# Três defesas, em ordem:
#
# 1. Binário primeiro. Instala só do RSPM, que serve o binário da versão que
#    ele já compilou. Um dia de atraso de versão é irrelevante aqui; um
#    boletim perdido não é.
# 2. Fonte como reserva. O que o RSPM não entregar é tentado de novo com os
#    repositórios padrão (CRAN em fonte). As bibliotecas de sistema para
#    compilar vêm do passo apt dos workflows.
# 3. Opcional é opcional. ggiraph só dá tooltip e zoom ao relatório mensal —
#    o boletim semanal nem o usa, e R/graficos.R já cai para o gráfico
#    estático sem ele (CLAUDE.md). Ausência de opcional vira aviso no log,
#    nunca falha.

obrigatorios <- c(
  "rbcb", "sidrar", "dplyr", "tidyr", "lubridate", "slider",
  "ggplot2", "scales", "knitr", "rmarkdown", "kableExtra", "testthat"
)
opcionais <- c("ggiraph")

faltando <- function(pkgs) setdiff(pkgs, rownames(installed.packages()))

instalar <- function(pkgs) {
  pendentes <- faltando(pkgs)
  if (length(pendentes) == 0) {
    return(character())
  }

  rspm <- Sys.getenv("RSPM")
  if (nzchar(rspm)) {
    install.packages(pendentes, repos = c(RSPM = rspm))
    pendentes <- faltando(pendentes)
    if (length(pendentes) > 0) {
      message(
        "Sem binario no RSPM para: ", paste(pendentes, collapse = ", "),
        ". Tentando os repositorios padrao (codigo-fonte)."
      )
    }
  }

  if (length(pendentes) > 0) {
    install.packages(pendentes)
  }
  faltando(pkgs)
}

sem_obrigatorio <- instalar(obrigatorios)
sem_opcional <- instalar(opcionais)

if (length(sem_opcional) > 0) {
  # Anotação do GitHub Actions: aparece no resumo da execução sem falhar o job.
  cat(
    "::warning::Pacotes opcionais NAO instalados: ",
    paste(sem_opcional, collapse = ", "),
    ". Os graficos do relatorio mensal saem estaticos; o boletim nao e afetado.\n",
    sep = ""
  )
}

if (length(sem_obrigatorio) > 0) {
  stop("Pacotes obrigatorios NAO instalados: ", paste(sem_obrigatorio, collapse = ", "))
}

cat(
  "Pacotes prontos. Versoes:\n",
  paste0(
    "  ", c(obrigatorios, setdiff(opcionais, sem_opcional)), " ",
    vapply(
      c(obrigatorios, setdiff(opcionais, sem_opcional)),
      function(p) as.character(packageVersion(p)),
      character(1)
    ),
    collapse = "\n"
  ),
  "\n",
  sep = ""
)
