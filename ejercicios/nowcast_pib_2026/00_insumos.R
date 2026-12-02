# 00. Copia los insumos del corte desde el SIE a datos/<corte>/ y registra su sha256.
# L0 (archivos del BCR) viene de data/L0_raw; las series mensuales, de la L3 que declara el corte.
# Se corre una vez por corte; los demás scripts leen solo de datos/<corte>/.
# Los archivos copiados NO se versionan (ADR-008); el manifiesto con las huellas sí.
source("config.R", encoding = "UTF-8")

dir.create(DIR_DATOS, recursive = TRUE, showWarnings = FALSE)
l0 <- file.path(RUTA_SIE, "data/L0_raw"); l3 <- file.path(RUTA_SIE, C$l3)
todos_l0 <- list.files(l0, recursive = TRUE, full.names = TRUE)

origen <- c(vapply(INSUMOS_L0, function(f) { p <- todos_l0[basename(todos_l0) == f]; if (!length(p)) stop("No se encontró ", f, " en ", l0); p[1] }, ""),
            file.path(l3, INSUMOS_L3))
stopifnot("Falta un insumo de L3" = all(file.exists(origen)))
file.copy(origen, file.path(DIR_DATOS, basename(origen)), overwrite = TRUE)

stopifnot("Falta el reporte de la UT" = file.exists(REPORTE_UT))
archivos <- c(file.path(DIR_DATOS, basename(origen)), REPORTE_UT)
rel <- function(p) sub(paste0("^", RUTA_SIE, "/?"), "", p)
man <- data.frame(archivo = basename(archivos), origen = c(rel(origen), "reporte UT descargado a mano el 15/11/2026"),
                  sha256 = vapply(archivos, function(f) as.character(openssl::sha256(file(f))), ""))
utils::write.csv(man, file.path("datos", sprintf("manifiesto_insumos_%s.csv", CORTE)), row.names = FALSE)
message("Corte ", CORTE, ": insumos copiados: ", nrow(man))
