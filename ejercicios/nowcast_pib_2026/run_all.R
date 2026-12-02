# Ejecuta todo el ejercicio del corte elegido (unos 15 segundos).
# Antes, una sola vez: instalar_paquetes.R y, por cada corte, 00_insumos.R.
# Corte: variable de entorno NOWCAST_CORTE ("2026-11-15" o "2026-12-01", por defecto el último).
source("config.R", encoding = "UTF-8")
pasos <- c("01_agregado.R", "02_evaluacion.R", "03_sectorial.R", "04_tiempo_real.R", "05_figuras.R", "06_hoja_calculo.R")
# La referencia de Python solo existe para el corte original del 15-nov.
if (!requireNamespace("openxlsx", quietly = TRUE)) { message("openxlsx no está instalado: se omite 06_hoja_calculo.R"); pasos <- setdiff(pasos, "06_hoja_calculo.R") }
if (CORTE == "2026-11-15") pasos <- c(pasos, "99_verificar.R")
cat("Corte:", CORTE, "-", C$descripcion, "\n")
t0 <- Sys.time()
for (p in pasos) {
  cat("\n==>", p, "\n")
  source(p, local = new.env(), encoding = "UTF-8", echo = FALSE)
}
cat(sprintf("\nListo en %.0f s. Resultados en %s, figuras en %s.\n", as.numeric(difftime(Sys.time(), t0, units = "secs")), DIR_RES, DIR_FIG))
