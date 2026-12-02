# Configuración del ejercicio. Todo lo que cambia de un corte a otro está en CORTES.
# El corte se elige con la variable de entorno NOWCAST_CORTE (por defecto, el más reciente).

# Raíz del repo SIE (solo se lee; el ejercicio escribe únicamente en esta carpeta)
RUTA_SIE <- normalizePath(file.path(getwd(), "..", ".."), winslash = "/", mustWork = TRUE)

ANIOS_EVAL <- c(2014:2019, 2022:2025)

# Cada corte fija: qué archivos de L0 usa, de dónde salen las series de L3, y el último mes de cada
# indicador que se conocía en ese corte. Estos últimos meses definen el conjunto de información tanto
# del nowcast como de la evaluación en pseudo-tiempo real (se replica el mismo calendario de
# publicación en cada año). Delegada al agente; se puede reabrir.
CORTES <- list(
  "2026-11-15" = list(
    descripcion = "Mediados de noviembre de 2026 (ejercicio original, 18-nov)",
    pib = "2026-10-01", ivae = "2026-11-02",
    ivae_extra = c("2026-08-25", "2026-10-01"), pib_extra = "2026-08-06",
    l3 = "data/conjuntos/corte_f6/L3_master",
    m_ivae = 8, m_rem = 9, m_ut = 10,
    reporte_ut = "datos/UT_demanda_total_2026_2026-11-15.csv"),
  "2026-12-01" = list(
    descripcion = "Inicio de diciembre de 2026 (captura de la ventana 2026-12)",
    pib = "2026-10-01", ivae = "2026-12-01",
    ivae_extra = c("2026-08-25", "2026-10-01", "2026-11-02"), pib_extra = "2026-08-06",
    l3 = "data/L3_master",
    m_ivae = 9, m_rem = 10, m_ut = 10,
    reporte_ut = "datos/UT_demanda_total_2026_2026-11-15.csv")
)
CORTE <- Sys.getenv("NOWCAST_CORTE", "2026-12-01")
stopifnot("Corte desconocido: revise NOWCAST_CORTE" = CORTE %in% names(CORTES))
C <- CORTES[[CORTE]]

# Carpetas de trabajo del corte
DIR_DATOS <- file.path("datos", CORTE)
DIR_RES   <- file.path("resultados", CORTE)
DIR_FIG   <- file.path("figuras", CORTE)
REPORTE_UT <- C$reporte_ut
MES_UT <- C$m_ut

# Archivo de la fuente Inter (variable) instalada en Windows
RUTA_INTER <- file.path(Sys.getenv("LOCALAPPDATA"), "Microsoft/Windows/Fonts/Inter-VariableFont_opsz,wght.ttf")

# Insumos: archivos de L0 (por nombre) y series de L3 (por nombre) que se copian a datos/<corte>/
INSUMOS_L0 <- c(sprintf("BCR_pib_t_indices_volumen_sa_%s.xlsx", c(C$pib, C$pib_extra)),
                sprintf("BCR_pib_t_indices_volumen_nsa_%s.xlsx", c(C$pib, C$pib_extra)),
                sprintf("BCR_pib_t_nominal_%s.xlsx", C$pib),
                sprintf("BCR_ivae_vigente_%s.xlsx", c(C$ivae, C$ivae_extra)))
INSUMOS_L3 <- c("BCR_REMESAS_REAL_NSA_M.csv", "BCR_EXPORT_FOB_NOM_NSA_M.csv", "UT_DEMANDA_ELEC_GWH_NSA_M.csv")

source("R/funciones.R", encoding = "UTF-8")
source("R/datos.R", encoding = "UTF-8")
