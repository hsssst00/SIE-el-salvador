# 04. Evolución del nowcast en tiempo real: repite la estimación con las
# publicaciones del PIB y del IVAE disponibles en tres momentos de 2026.
# Solo usa los dos puentes basados en el IVAE (no hay vintages anteriores de
# remesas, exportaciones ni UT).
source("config.R", encoding = "UTF-8")
todos <- data.frame(momento = c("Fines de agosto", "Inicios de octubre", "Mediados de noviembre", "Inicios de diciembre"),
                    pib = c("2026-08-06", "2026-10-01", "2026-10-01", "2026-10-01"),
                    ivae = c("2026-08-25", "2026-10-01", "2026-11-02", "2026-12-01"))
momentos <- todos[todos$ivae <= C$ivae, ]   # solo los momentos conocidos en el corte
filas <- list()
for (i in seq_len(nrow(momentos))) {
  sa  <- leer_pib(file.path(DIR_DATOS, paste0("BCR_pib_t_indices_volumen_sa_", momentos$pib[i], ".xlsx")))
  nsa <- leer_pib(file.path(DIR_DATOS, paste0("BCR_pib_t_indices_volumen_nsa_", momentos$pib[i], ".xlsx")))
  iv  <- leer_ivae(file.path(DIR_DATOS, paste0("BCR_ivae_vigente_", momentos$ivae[i], ".xlsx")))
  fut <- seq(max(sa$t) + 1L, per_q(2026, 4))
  ivx <- completar(iv, per_m(2026, 12), "dlog"); yi <- dlog(trim(ivx), 4)
  Xiv <- merge(como_df(yi, "iv"), data.frame(t = yi$t + 1L, iv_l1 = yi$v), by = "t", all.x = TRUE)
  mods <- list(QQ = c(puente_qq(sa, trim(ivx), fut), list(h = sa)), YOY = c(puente_yoy(nsa, Xiv, fut), list(h = nsa)))
  g <- sapply(mods, function(r) { s2 <- rbind(r$h, data.frame(t = fut, v = r$lv)); yr <- anio(s2$t, 4)
                                  100 * (mean(s2$v[yr == 2026]) / mean(s2$v[yr == 2025]) - 1) })
  yoy <- sapply(mods, function(r) { s2 <- structure(rbind(r$h, data.frame(t = fut, v = r$lv)), f = 4)
                                    100 * (valor(s2, per_q(2026, 2:4)) / valor(s2, per_q(2025, 2:4)) - 1) })
  filas[[i]] <- data.frame(momento = momentos$momento[i], pib_hasta = lab_q(max(sa$t)),
                           ivae_hasta = sprintf("%d-%02d", max(iv$t) %/% 12, max(iv$t) %% 12 + 1),
                           g_QQ = g[["QQ"]], g_YOY = g[["YOY"]], g_promedio = mean(g),
                           yoy_T2 = mean(yoy[1, ]), yoy_T3 = mean(yoy[2, ]), yoy_T4 = mean(yoy[3, ]))
}
rt <- do.call(rbind, filas); guardar(rt, "tiempo_real.csv")
print(rt[, c("momento", "pib_hasta", "ivae_hasta", "g_QQ", "g_YOY", "g_promedio")], digits = 4, row.names = FALSE)
