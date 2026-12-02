# 01. Nowcast agregado de 2026-T3, pronóstico de 2026-T4 y crecimiento anual 2026
source("config.R", encoding = "UTF-8")
d <- cargar_datos()

out <- nowcast(2026, d, MES_UT, detalle = TRUE, m_ivae = C$m_ivae, m_rem = C$m_rem)
guardar(out$res, "agregado_2026.csv")

# coeficientes de los tres puentes
coefs <- do.call(rbind, lapply(c("PUENTE_IVAE_QQ", "PUENTE_IVAE_YOY", "PUENTE_MULTI"), function(nm) {
  s <- summary(out$modelos[[nm]]$modelo)$coefficients
  data.frame(modelo = nm, regresor = rownames(s), coef = s[, 1], t = s[, 3], n = stats::nobs(out$modelos[[nm]]$modelo),
             R2 = summary(out$modelos[[nm]]$modelo)$r.squared)
}))
guardar(coefs, "coeficientes_agregado.csv")

# indicadores mensuales de 2026, observados y proyectados
ind <- Reduce(function(a, b) merge(a, b, by = "t", all = TRUE),
              Map(function(s, nm) como_df(hasta(s, per_m(2026, 12))[s$t >= per_m(2026, 1), ], nm), out$indicadores, names(out$indicadores)))
ind$mes <- sprintf("%d-%02d", ind$t %/% 12, ind$t %% 12 + 1)
guardar(ind, "indicadores_2026.csv")

# arrastre estadístico y crecimiento del primer semestre
sa <- d$sa; nsa <- d$nsa
m25 <- mean(valor(sa, per_q(2025, 1:4)))
arrastre <- 100 * (mean(c(valor(sa, per_q(2026, 1:2)), rep(valor(sa, per_q(2026, 2)), 2))) / m25 - 1)
h1 <- 100 * (sum(valor(nsa, per_q(2026, 1:2))) / sum(valor(nsa, per_q(2025, 1:2))) - 1)
yoy_sa <- dlog(sa, 4); yoy_sa <- data.frame(trimestre = lab_q(yoy_sa$t), yoy_sa = 100 * (exp(yoy_sa$v) - 1))
guardar(utils::tail(yoy_sa, 6), "tasas_trimestrales_sa_bcr.csv")
guardar(data.frame(concepto = c("Arrastre 2026 si T3 = T4 = T2 (%)", "Crecimiento interanual 2026-S1 (%)", "Crecimiento 2026 central (%)"),
                   valor = c(arrastre, h1, out$res$g_anual[out$res$modelo == "CENTRAL"])), "resumen_agregado.csv")
print(out$res[, c("modelo", "g_anual", "yoy_T3", "yoy_T4")], digits = 4, row.names = FALSE)
