# 02. Evaluación pseudo-tiempo-real: el mismo conjunto de información de
# mediados de noviembre en cada año de ANIOS_EVAL (datos finales).
source("config.R", encoding = "UTF-8")
d <- cargar_datos()
ga <- crec_anual(d$sa)
yoy_nsa <- dlog(d$nsa, 4)

filas <- list()
for (Y in ANIOS_EVAL) {
  r <- nowcast(Y, d, MES_UT, m_ivae = C$m_ivae, m_rem = C$m_rem)
  filas[[as.character(Y)]] <- data.frame(anio = Y, modelo = r$modelo, g_est = r$g_anual, g_real = ga[[as.character(Y)]],
    yoyT3_est = r$yoy_T3, yoyT3_real = 100 * (exp(valor(yoy_nsa, per_q(Y, 3))) - 1),
    yoyT4_est = r$yoy_T4, yoyT4_real = 100 * (exp(valor(yoy_nsa, per_q(Y, 4))) - 1))
}
ev <- do.call(rbind, filas); ev$err_g <- ev$g_est - ev$g_real
guardar(ev, "evaluacion_por_anio.csv")

rmse <- function(e) sqrt(mean(e^2))
met <- do.call(rbind, lapply(split(ev, ev$modelo), function(x) data.frame(modelo = x$modelo[1],
  RMSE_anual = rmse(x$err_g), MAE_anual = mean(abs(x$err_g)), sesgo_anual = mean(x$err_g),
  RMSE_yoyT3 = rmse(x$yoyT3_est - x$yoyT3_real), RMSE_yoyT4 = rmse(x$yoyT4_est - x$yoyT4_real))))
guardar(met, "evaluacion_metricas.csv")

c26 <- utils::read.csv(file.path(DIR_RES, "agregado_2026.csv"))
cen <- c26$g_anual[c26$modelo == "CENTRAL"]; r_c <- met$RMSE_anual[met$modelo == "CENTRAL"]
ic <- data.frame(central = cen, rmse = r_c, ic90_inf = cen - 1.645 * r_c, ic90_sup = cen + 1.645 * r_c)
guardar(ic, "intervalo_2026.csv")
print(met[order(met$RMSE_anual), c("modelo", "RMSE_anual")], digits = 3, row.names = FALSE); print(ic, digits = 4)
