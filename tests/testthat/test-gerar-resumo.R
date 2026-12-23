# Testes do resumo semanal: de que data partem as variações de câmbio e Selic.
#
# Defeito de origem: em 15/12/2026 o boletim rodou antes da cotação do dia. O
# câmbio era o de 14/12 e os doze meses contavam de 15/12/2025; o revisor
# reprovou e a edição não saiu.

# Ambiente próprio: gerar_resumo.R resolve caminhos a partir da raiz, e o teste
# troca DIR_DADOS por uma pasta temporária sem afetar os outros arquivos.
carregar_resumo <- function(series) {
  anterior <- setwd(rprojroot_raiz())
  on.exit(setwd(anterior))
  amb <- new.env(parent = globalenv())
  source(file.path("R", "gerar_resumo.R"), local = amb)
  pasta <- tempfile("dados")
  dir.create(pasta)
  for (nome in names(series)) {
    utils::write.csv(series[[nome]], file.path(pasta, nome), row.names = FALSE)
  }
  amb$DIR_DADOS <- pasta
  amb
}

serie_diaria <- function(...) {
  v <- c(...)
  data.frame(data = names(v), valor = unname(v))
}

test_that("câmbio conta os doze meses da data da cotação, não da data do boletim", {
  # Valores do SGS 1. 14/12/2025 é domingo: vale a sexta, 12/12.
  amb <- carregar_resumo(list(cambio.csv = serie_diaria(
    "2025-12-12" = 5.4011, "2025-12-15" = 5.3929, "2025-12-31" = 5.5024,
    "2026-11-13" = 5.6518, "2026-12-14" = 5.7686
  )))
  linha <- amb$calcular_cambio(as.Date("2026-12-15"))
  expect_equal(linha$data_ref, "2026-12-14")
  expect_equal(linha$var_12m, round((5.7686 / 5.4011 - 1) * 100, 2)) # 6,80
  expect_equal(linha$var_mes, round((5.7686 / 5.6518 - 1) * 100, 2)) # 2,07
  expect_equal(linha$var_ano, round((5.7686 / 5.5024 - 1) * 100, 2)) # 4,84
})

test_that("na virada do ano a cotação de 31/12 não é comparada com ela mesma", {
  amb <- carregar_resumo(list(cambio.csv = serie_diaria(
    "2025-12-31" = 5.00, "2026-11-30" = 5.40, "2026-12-31" = 5.50
  )))
  linha <- amb$calcular_cambio(as.Date("2027-01-04"))
  expect_equal(linha$data_ref, "2026-12-31")
  expect_equal(linha$var_ano, 10)
})

test_that("Selic usa a mesma regra de datas", {
  amb <- carregar_resumo(list(selic.csv = serie_diaria(
    "2025-12-31" = 15.00, "2026-11-30" = 14.00, "2026-12-31" = 13.75
  )))
  linha <- amb$calcular_selic(as.Date("2027-01-04"))
  expect_equal(linha$var_ano, -1.25)
  expect_equal(linha$var_mes, -0.25)
})
