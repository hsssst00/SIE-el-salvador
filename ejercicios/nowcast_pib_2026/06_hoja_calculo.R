# 06. Libro de Excel con el cálculo de pesos y aportes al crecimiento 2026,
# con fórmulas vivas (amarillo = dato de entrada, verde = fórmula).
source("config.R", encoding = "UTF-8")
library(openxlsx)
S <- cargar_sectores(); NOM <- S$NOM
anio_t <- function(t) t %/% 4L
sect <- utils::read.csv(file.path(DIR_RES, "sectorial_2026.csv"))
ps <- sect[sect$modelo == "PUENTE_SECT", ]

ETIQ <- c(AGRO = "Agricultura, ganadería y pesca", IPI = "Industria, minería, electricidad y agua",
          CONSTRUCCION = "Construcción", COMERCIO_TRANSP_ALOJ = "Comercio, transporte, hoteles y restaurantes",
          INFO_COM = "Telecomunicaciones e informática", FINANCIERAS = "Bancos y seguros",
          INMOBILIARIAS = "Alquiler y venta de inmuebles", PROF_ADMIN_OTROS = "Servicios profesionales y otros servicios",
          GOB_EDU_SALUD = "Gobierno, educación y salud", IMPUESTOS = "Impuestos sobre productos, netos de subsidios")
grupo_de <- setNames(rep(names(GRUPOS), lengths(GRUPOS)), unlist(GRUPOS))

h <- leer_hoja(file.path(DIR_DATOS, sprintf("BCR_pib_t_nominal_%s.xlsx", C$pib))); i0 <- which(grepl("^2 A\\.", h$lab))[1]
nombres <- sub("^[0-9]+ ", "", h$lab[i0:(i0 + 21)]); names(nombres) <- c(LETTERS[1:19], "VAB", "IMP", "PIB")
codigos <- c(LETTERS[1:19], "IMP")
n25 <- NOM[anio_t(NOM$t) == 2025, ]; stopifnot(nrow(n25) == 4)

wb <- createWorkbook()
st_tit <- createStyle(textDecoration = "bold", fontSize = 12)
st_cab <- createStyle(textDecoration = "bold", fgFill = "#D9D9D9", wrapText = TRUE, border = "Bottom")
st_in  <- createStyle(fgFill = "#FFF2CC", numFmt = "#,##0.00")
st_inp <- createStyle(fgFill = "#FFF2CC", numFmt = "0.000")
st_fx  <- createStyle(fgFill = "#E2EFDA", numFmt = "#,##0.00")
st_pct <- createStyle(fgFill = "#E2EFDA", numFmt = "0.00%")
st_pts <- createStyle(fgFill = "#E2EFDA", numFmt = "0.000")
st_wrap <- createStyle(wrapText = TRUE, valign = "top")

# ---- Notas -----------------------------------------------------------------
addWorksheet(wb, "Notas")
notas <- c(paste0("Cálculo de pesos y aportes al crecimiento del PIB 2026. Estimación anticipada (nowcast) del INVE, corte de información: ", CORTE, "."), "",
  "Colores de las celdas:", "  Amarillo: dato de entrada (valor tomado de la fuente o del modelo).", "  Verde: fórmula calculada en esta hoja.", "",
  "Hoja 1_Nominal_2025: valores trimestrales de 2025 a precios corrientes del BCR para las 20 actividades y los impuestos sobre productos, netos de subsidios. El peso de cada fila es su total anual dividido entre el PIB. La fila de diferencia comprueba que el valor agregado más los impuestos reproduce el PIB publicado.",
  "Hoja 2_Pesos_y_aportes: agrupa las actividades en los 10 grupos del informe (las 9 agrupaciones del IVAE más los impuestos). El aporte de cada grupo es su peso nominal de 2025 multiplicado por su crecimiento estimado de 2026. La suma de los aportes coincide con el crecimiento del PIB obtenido por agregación encadenada.",
  "Hoja 3_Peso_impuestos_historia: evolución del peso de los impuestos netos en el PIB nominal de 2005 a 2025.", "",
  "Por qué pesos nominales del año anterior: los índices de volumen del BCR son encadenados; el crecimiento de cada año se mide a precios del año anterior. Ponderar cada componente por su participación nominal en 2025 es coherente con ese método.", "",
  "Origen del crecimiento estimado 2026 (columna D de la hoja 2): sale de las ecuaciones puente sectoriales del script 03_sectorial.R (archivo resultados/sectorial_2026.csv, modelo PUENTE_SECT).")
writeData(wb, "Notas", data.frame(x = notas), colNames = FALSE)
setColWidths(wb, "Notas", 1, 120); addStyle(wb, "Notas", st_wrap, rows = seq_along(notas), cols = 1)
addStyle(wb, "Notas", st_tit, rows = 1, cols = 1, stack = TRUE)

# ---- 1_Nominal_2025 ---------------------------------------------------------
s1 <- "1_Nominal_2025"; addWorksheet(wb, s1)
writeData(wb, s1, "PIB trimestral a precios corrientes, 2025 (millones de US$). Fuente: BCR, PIB T producción y gasto, captura del 1-oct-2026.", startRow = 1)
addStyle(wb, s1, st_tit, rows = 1, cols = 1)
writeData(wb, s1, t(c("Código", "Actividad (nombre del BCR)", "Grupo del informe", paste0("2025-T", 1:4), "Total 2025", "Peso en el PIB 2025")), startRow = 3, colNames = FALSE)
addStyle(wb, s1, st_cab, rows = 3, cols = 1:9, gridExpand = TRUE)
r <- 4:23
writeData(wb, s1, data.frame(codigos, nombres[codigos], ETIQ[grupo_de[codigos]]), startRow = 4, colNames = FALSE)
writeData(wb, s1, t(as.matrix(n25[, codigos])), startRow = 4, startCol = 4, colNames = FALSE)
writeFormula(wb, s1, paste0("SUM(D", r, ":G", r, ")"), startCol = 8, startRow = 4)
writeFormula(wb, s1, paste0("H", r, "/$H$25"), startCol = 9, startRow = 4)
writeData(wb, s1, c("Valor agregado bruto (suma de las 20 actividades)", "PIB (valor agregado + impuestos netos)", "PIB publicado por el BCR (comprobación)",
                    "Diferencia con el PIB publicado (redondeo de las cifras del BCR; la suma de las 20 actividades difiere en 0.1 del valor agregado publicado)"), startCol = 2, startRow = 24)
for (j in 4:7) { L <- LETTERS[j]
  writeFormula(wb, s1, paste0("SUM(", L, "4:", L, "22)"), startCol = j, startRow = 24)
  writeFormula(wb, s1, paste0(L, "24+", L, "23"), startCol = j, startRow = 25)
  writeFormula(wb, s1, paste0("ROUND(", L, "25-", L, "26,6)"), startCol = j, startRow = 27) }
writeData(wb, s1, t(n25$PIB), startCol = 4, startRow = 26, colNames = FALSE)
writeFormula(wb, s1, c("SUM(D24:G24)", "SUM(D25:G25)", "SUM(D26:G26)", "ROUND(H25-H26,6)"), startCol = 8, startRow = 24)
writeFormula(wb, s1, c("H24/$H$25", "H25/$H$25"), startCol = 9, startRow = 24)
addStyle(wb, s1, st_in, rows = c(4:23, 26), cols = 4:7, gridExpand = TRUE)
addStyle(wb, s1, st_fx, rows = c(24, 25, 27), cols = 4:7, gridExpand = TRUE)
addStyle(wb, s1, st_fx, rows = 4:27, cols = 8, gridExpand = TRUE)
addStyle(wb, s1, st_pct, rows = 4:25, cols = 9, gridExpand = TRUE)
setColWidths(wb, s1, 1:9, c(8, 60, 42, rep(11, 5), 12))

# ---- 2_Pesos_y_aportes ------------------------------------------------------
s2 <- "2_Pesos_y_aportes"; addWorksheet(wb, s2)
writeData(wb, s2, "Peso de cada grupo en 2025, crecimiento estimado 2026 y aporte al crecimiento del PIB", startRow = 1)
addStyle(wb, s2, st_tit, rows = 1, cols = 1)
writeData(wb, s2, t(c("Grupo del informe", "Valor nominal 2025 (millones de US$)", "Peso en el PIB 2025", "Crecimiento estimado 2026 (%)", "Aporte al crecimiento del PIB 2026 (puntos)")), startRow = 3, colNames = FALSE)
addStyle(wb, s2, st_cab, rows = 3, cols = 1:5, gridExpand = TRUE)
g <- ps[ps$grupo != "PIB", ]; g <- g[order(-g$contrib), ]; r2 <- 3 + seq_len(nrow(g)); rt <- max(r2) + 1
writeData(wb, s2, ETIQ[g$grupo], startRow = 4)
writeFormula(wb, s2, sprintf("SUMIF('%s'!$C$4:$C$23,A%d,'%s'!$H$4:$H$23)", s1, r2, s1), startCol = 2, startRow = 4)
writeFormula(wb, s2, sprintf("B%d/$B$%d", r2, rt), startCol = 3, startRow = 4)
writeData(wb, s2, round(g$g_anual, 3), startCol = 4, startRow = 4)
writeFormula(wb, s2, sprintf("C%d*D%d", r2, r2), startCol = 5, startRow = 4)
writeData(wb, s2, "Total (PIB)", startRow = rt)
for (j in 2:3) writeFormula(wb, s2, sprintf("SUM(%s4:%s%d)", LETTERS[j], LETTERS[j], rt - 1), startCol = j, startRow = rt)
writeFormula(wb, s2, sprintf("SUM(E4:E%d)", rt - 1), startCol = 5, startRow = rt)
writeData(wb, s2, c("Comprobaciones", "PIB nominal 2025 de la hoja 1", "Crecimiento del PIB 2026 por agregación encadenada (modelo, dato de entrada)",
                    "Diferencia entre la suma de aportes y el crecimiento encadenado (puntos)"), startRow = rt + 2)
writeFormula(wb, s2, sprintf("'%s'!H25", s1), startCol = 2, startRow = rt + 3)
writeData(wb, s2, round(ps$g_anual[ps$grupo == "PIB"], 3), startCol = 5, startRow = rt + 4)
writeFormula(wb, s2, sprintf("E%d-E%d", rt, rt + 4), startCol = 5, startRow = rt + 5)
addStyle(wb, s2, st_fx, rows = c(r2, rt, rt + 3), cols = 2, gridExpand = TRUE)
addStyle(wb, s2, st_pct, rows = c(r2, rt), cols = 3, gridExpand = TRUE)
addStyle(wb, s2, st_inp, rows = r2, cols = 4, gridExpand = TRUE)
addStyle(wb, s2, st_pts, rows = c(r2, rt, rt + 5), cols = 5, gridExpand = TRUE)
addStyle(wb, s2, st_inp, rows = rt + 4, cols = 5)
addStyle(wb, s2, createStyle(textDecoration = "bold"), rows = c(rt, rt + 2), cols = 1, stack = TRUE)
setColWidths(wb, s2, 1:5, c(70, 18, 14, 16, 22))

# ---- 3_Peso_impuestos_historia ---------------------------------------------
s3 <- "3_Peso_impuestos_historia"; addWorksheet(wb, s3)
writeData(wb, s3, "Peso de los impuestos sobre productos, netos de subsidios, en el PIB nominal (millones de US$, suma de los cuatro trimestres)", startRow = 1)
addStyle(wb, s3, st_tit, rows = 1, cols = 1)
yy <- 2005:2025
ah <- data.frame(Año = yy, `Impuestos netos` = sapply(yy, function(a) sum(NOM$IMP[anio_t(NOM$t) == a])),
                 PIB = sapply(yy, function(a) sum(NOM$PIB[anio_t(NOM$t) == a])), check.names = FALSE)
writeData(wb, s3, ah, startRow = 3, headerStyle = st_cab)
r3 <- 3 + seq_along(yy)
writeData(wb, s3, "Peso en el PIB", startCol = 4, startRow = 3); addStyle(wb, s3, st_cab, rows = 3, cols = 4)
writeFormula(wb, s3, sprintf("B%d/C%d", r3, r3), startCol = 4, startRow = 4)
addStyle(wb, s3, st_in, rows = r3, cols = 2:3, gridExpand = TRUE); addStyle(wb, s3, st_pct, rows = r3, cols = 4)
setColWidths(wb, s3, 1:4, c(8, 16, 14, 14))

dir.create(DIR_RES, recursive = TRUE, showWarnings = FALSE)

# openxlsx 4.2.9 deja referencias a xl/drawings/*.xml que no escribe; algunos
# lectores (p. ej. openpyxl) rechazan el archivo. Se eliminan las referencias huérfanas.
limpiar_xlsx <- function(ruta) {
  tmp <- tempfile(); utils::unzip(ruta, exdir = tmp)
  existentes <- list.files(tmp, recursive = TRUE, all.files = TRUE)
  ct <- file.path(tmp, "[Content_Types].xml"); x <- paste(readLines(ct, warn = FALSE, encoding = "UTF-8"), collapse = "")
  ov <- regmatches(x, gregexpr("<Override PartName=\"/[^\"]+\"[^>]*/>", x))[[1]]
  partes <- sub("^<Override PartName=\"/([^\"]+)\".*$", "\\1", ov)
  for (k in which(!partes %in% existentes)) x <- sub(ov[k], "", x, fixed = TRUE)
  writeLines(x, ct, useBytes = TRUE)
  for (r in list.files(file.path(tmp, "xl", "worksheets", "_rels"), full.names = TRUE)) {
    y <- paste(readLines(r, warn = FALSE, encoding = "UTF-8"), collapse = "")
    rel <- regmatches(y, gregexpr("<Relationship [^>]*/>", y))[[1]]
    dest <- sub("^.*Target=\"\\.\\./([^\"]+)\".*$", "xl/\\1", rel)
    for (k in which(grepl("Target=\"\\.\\./", rel) & !dest %in% existentes)) y <- sub(rel[k], "", y, fixed = TRUE)
    writeLines(y, r, useBytes = TRUE)
  }
  file.remove(ruta); zip::zipr(ruta, file.path(tmp, list.files(tmp, all.files = TRUE, no.. = TRUE)), include_directories = FALSE)
  unlink(tmp, recursive = TRUE); invisible(ruta)
}
saveWorkbook(wb, file.path(DIR_RES, "calculo_pesos_y_aportes_2026.xlsx"), overwrite = TRUE)
limpiar_xlsx(file.path(DIR_RES, "calculo_pesos_y_aportes_2026.xlsx"))

# comprobación en R de lo que calcularán las fórmulas
tot <- colSums(n25[, codigos]); pib <- sum(n25$PIB)
peso_imp <- sum(n25$IMP) / pib
aporte <- sapply(g$grupo, function(k) sum(tot[GRUPOS[[k]]]) / sum(tot)) * round(g$g_anual, 3)
message(sprintf("Libro guardado. PIB nominal 2025 = %.1f; peso impuestos = %.2f %%; suma de aportes = %.3f; dif. vs PIB 20 act.+imp = %.2f",
                pib, 100 * peso_imp, sum(aporte), sum(tot) - pib))
