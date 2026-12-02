# 99. Verificación: compara los resultados de R con la referencia del
# ejercicio original en Python (referencia_python.json) y con las cifras
# publicadas en el informe del INVE.
source("config.R", encoding = "UTF-8")
stopifnot("La referencia de Python es del corte 2026-11-15" = CORTE == "2026-11-15")
ref <- jsonlite::fromJSON("referencia_python.json")
lee <- function(f) utils::read.csv(file.path(DIR_RES, f))
ag <- lee("agregado_2026.csv"); ev <- lee("evaluacion_metricas.csv"); se <- lee("sectorial_2026.csv")
tr <- lee("tiempo_real.csv"); rs <- lee("resumen_agregado.csv"); ic <- lee("intervalo_2026.csv")
sev <- lee("sectorial_evaluacion_metricas.csv")
chk <- list()
prueba <- function(nombre, r, p, tol = 1e-3) chk[[length(chk) + 1]] <<- data.frame(prueba = nombre, R = r, referencia = p, dif = abs(r - p), ok = abs(r - p) <= tol)

for (m in names(ref$agregado_2026)) for (v in c("g_anual", "yoy_T3", "yoy_T4"))
  prueba(paste("agregado", m, v), ag[ag$modelo == m, v], ref$agregado_2026[[m]][[v]])
for (m in names(ref$rmse_agregado)) prueba(paste("RMSE", m), ev$RMSE_anual[ev$modelo == m], ref$rmse_agregado[[m]])
rp <- ref$sectorial_2026
for (i in seq_len(nrow(rp))) { k <- se$modelo == rp$modelo[i] & se$grupo == rp$grupo[i]
  for (v in c("peso", "g_anual", "contrib", "yoy_T3", "yoy_T4")) prueba(paste("sector", rp$modelo[i], rp$grupo[i], v), se[k, v], rp[i, v]) }
rr <- ref$rmse_sectorial
for (i in seq_len(nrow(rr))) prueba(paste("RMSE sector", rr$modelo[i], rr$grupo[i]), sev$RMSE[sev$modelo == rr$modelo[i] & sev$grupo == rr$grupo[i]], rr$err[i], tol = 1e-3)
mom <- c(agosto = 1, octubre = 2, noviembre = 3)
for (m in names(mom)) { p <- ref$tiempo_real[[m]]
  prueba(paste("tiempo real", m, "g_QQ"), tr$g_QQ[mom[m]], p$g_QQ); prueba(paste("tiempo real", m, "g_YOY"), tr$g_YOY[mom[m]], p$g_YOY)
  prueba(paste("tiempo real", m, "promedio"), tr$g_promedio[mom[m]], p$promedio) }
# cifras del informe (redondeadas a 2 decimales)
pub <- function(nombre, r, p) prueba(paste("informe:", nombre), round(r, 2), p, tol = 0.005 + 1e-9)
pub("crecimiento central 2026", ag$g_anual[ag$modelo == "CENTRAL"], 4.48)
pub("IC90 inferior", ic$ic90_inf, 3.90); pub("IC90 superior", ic$ic90_sup, 5.06)
pub("arrastre", rs$valor[grepl("^Arrastre", rs$concepto)], 4.00)
pub("primer semestre", rs$valor[grepl("S1", rs$concepto)], 4.91)
pub("PIB por agregación sectorial", se$g_anual[se$modelo == "PUENTE_SECT" & se$grupo == "PIB"], 4.47)

res <- do.call(rbind, chk); res$dif <- signif(res$dif, 3)
utils::write.csv(res, file.path(DIR_RES, "verificacion.csv"), row.names = FALSE, fileEncoding = "UTF-8")
cat(sprintf("Verificación: %d de %d pruebas OK (máxima diferencia %.2g).\n", sum(res$ok), nrow(res), max(res$dif[!grepl("^informe", res$prueba)])))
if (!all(res$ok)) { print(res[!res$ok, ]); stop("Hay diferencias con la referencia: revise verificacion.csv en resultados/<corte>") } else cat("PASA\n")
