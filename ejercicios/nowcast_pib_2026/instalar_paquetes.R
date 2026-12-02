# Instala los paquetes que usa el proyecto (una sola vez).
pk <- c("readxl", "ggplot2", "openxlsx", "systemfonts", "ragg", "jsonlite", "openssl", "zip")
faltan <- pk[!vapply(pk, requireNamespace, logical(1), quietly = TRUE)]
if (length(faltan)) install.packages(faltan) else message("Todos los paquetes ya están instalados.")
# Opcional, para fijar versiones: install.packages("renv"); renv::init()
