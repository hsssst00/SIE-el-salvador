# Utilidades gráficas: paleta del informe y registro de la fuente Inter.
COL <- list(obs = "#5b7fa6", est = "#e07b39", neg = "grey60", fondo = "#14212f", linea = "#c9d6e3",
            grilla = "#26384b", tenue = "#8ea3b8")

# Inter está instalada como fuente variable (un solo archivo). Cada grosor con
# nombre es una "instancia" del archivo, a la que FreeType accede con el índice
# instancia * 65536. Así se registran Inter Medium e Inter Bold reales.
registrar_inter <- function(ruta = RUTA_INTER) {
  if (!file.exists(ruta)) {                       # buscar Inter entre las fuentes instaladas
    sf <- systemfonts::system_fonts()
    cand <- sf$path[sf$family == "Inter" & !sf$italic]
    if (length(cand)) ruta <- cand[1]
  }
  if (!file.exists(ruta)) { warning("No se encontró Inter en ", ruta, "; se usará la fuente sans del sistema."); options(nowcast.inter = FALSE); return(FALSE) }
  inst <- c(Regular = 4L, Medium = 5L, SemiBold = 6L, Bold = 7L)
  for (nm in names(inst)) systemfonts::register_font(paste0("InterINVE", nm), plain = list(ruta, inst[[nm]] * 65536L))
  options(nowcast.inter = TRUE); TRUE
}
fuente <- function(peso = "Regular") if (isTRUE(getOption("nowcast.inter"))) paste0("InterINVE", peso) else "sans"
