# 03. Nowcast por actividad: 9 agrupaciones del IVAE + impuestos netos,
# agregadas al PIB con índice encadenado (pesos nominales del año anterior).
source("config.R", encoding = "UTF-8")
s <- cargar_sectores()

# validación: la agregación reproduce el PIB oficial
pib_rec <- encadenar(s$G$idx, s$G$nom, names(GRUPOS))
dif <- max(abs(crec_anual(pib_rec) - crec_anual(structure(data.frame(t = s$SA$t, v = s$SA$PIB), f = 4)))[as.character(2006:2025)])
message(sprintf("Diferencia máxima entre el PIB reconstruido y el oficial (2006-2025): %.4f pp", dif))

r26 <- nowcast_sect(2026, s$G, s$ivs, C$m_ivae)
guardar(r26$res, "sectorial_2026.csv"); guardar(r26$coefs, "sectorial_coeficientes.csv")

real <- lapply(names(GRUPOS), function(g) crec_anual(structure(data.frame(t = s$G$idx$t, v = s$G$idx[[g]]), f = 4)))
names(real) <- names(GRUPOS); real$PIB <- crec_anual(structure(data.frame(t = s$SA$t, v = s$SA$PIB), f = 4))
ev <- do.call(rbind, lapply(ANIOS_EVAL, function(Y) {
  r <- nowcast_sect(Y, s$G, s$ivs, C$m_ivae)$res
  data.frame(anio = Y, modelo = r$modelo, grupo = r$grupo, err = r$g_anual - mapply(function(g) real[[g]][[as.character(Y)]], r$grupo))
}))
guardar(ev, "sectorial_evaluacion_por_anio.csv")
met <- stats::aggregate(err ~ modelo + grupo, ev, function(e) sqrt(mean(e^2))); names(met)[3] <- "RMSE"
guardar(met, "sectorial_evaluacion_metricas.csv")
print(subset(r26$res, modelo == "PUENTE_SECT")[, c("grupo", "peso", "g_anual", "contrib")], digits = 3, row.names = FALSE)
