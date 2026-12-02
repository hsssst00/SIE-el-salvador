# Carga de los insumos copiados en datos/<corte>/ por 00_insumos.R
cargar_datos <- function() {
  f <- function(x) file.path(DIR_DATOS, x)
  ut_sie <- leer_l3(f("UT_DEMANDA_ELEC_GWH_NSA_M.csv"))
  list(sa   = leer_pib(f(sprintf("BCR_pib_t_indices_volumen_sa_%s.xlsx", C$pib))),
       nsa  = leer_pib(f(sprintf("BCR_pib_t_indices_volumen_nsa_%s.xlsx", C$pib))),
       ivae = leer_ivae(f(sprintf("BCR_ivae_vigente_%s.xlsx", C$ivae))),
       rem  = leer_l3(f("BCR_REMESAS_REAL_NSA_M.csv")),
       fob  = leer_l3(f("BCR_EXPORT_FOB_NOM_NSA_M.csv")),
       ut   = leer_ut_reporte(REPORTE_UT, ut_sie))
}
cargar_sectores <- function() {
  f <- function(x) file.path(DIR_DATOS, x)
  SA <- leer_secciones(f(sprintf("BCR_pib_t_indices_volumen_sa_%s.xlsx", C$pib)))
  NOM <- leer_secciones(f(sprintf("BCR_pib_t_nominal_%s.xlsx", C$pib)))
  list(SA = SA, NOM = NOM, G = grupos(SA, NOM), ivs = leer_ivae_sect(f(sprintf("BCR_ivae_vigente_%s.xlsx", C$ivae))))
}
guardar <- function(df, nombre) {
  dir.create(DIR_RES, recursive = TRUE, showWarnings = FALSE)
  utils::write.csv(df, file.path(DIR_RES, nombre), row.names = FALSE, fileEncoding = "UTF-8")
  invisible(df)
}
