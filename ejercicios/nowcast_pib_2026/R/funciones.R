# =============================================================================
# Funciones del nowcast del PIB 2026 (traducción a R de nowcast_2026.py y
# nowcast_sectorial.py). Base R + readxl; sin dependencias de modelado.
#
# Representación de las series: data.frame(t, v), donde t es un entero de
# período: mensual t = año*12 + (mes-1); trimestral t = año*4 + (trim-1).
# El atributo "f" guarda la frecuencia (12 o 4).
# =============================================================================

## ---- utilidades ----
EXCL <- c(2020L, 2021L)          # años excluidos de toda estimación

# ==== utilidades de período ====
serie <- function(v, t0, f) structure(data.frame(t = t0 + seq_along(v) - 1L, v = as.numeric(v)), f = f)
per_m <- function(a, m) as.integer(a * 12 + m - 1)
per_q <- function(a, q) as.integer(a * 4 + q - 1)
anio  <- function(t, f) t %/% f
lab_q <- function(t) sprintf("%dT%d", t %/% 4, t %% 4 + 1)
frec  <- function(s) attr(s, "f")
hasta <- function(s, tmax) structure(s[s$t <= tmax, , drop = FALSE], f = frec(s))
valor <- function(s, tt) s$v[match(tt, s$t)]
valido <- function(t, f) !(anio(t, f) %in% EXCL)

# log-diferencia de orden k (1 = período anterior; 4 o 12 = interanual)
dlog <- function(s, k = 1) {
  v <- log(s$v) - log(valor(s, s$t - k))
  structure(data.frame(t = s$t, v = v)[!is.na(v), ], f = frec(s))
}

# promedio trimestral de una serie mensual (incluye trimestres parciales,
# igual que groupby().mean() en pandas)
trim <- function(s) {
  q <- (s$t %/% 12) * 4 + (s$t %% 12) %/% 3
  a <- tapply(s$v, q, mean)
  structure(data.frame(t = as.integer(names(a)), v = as.numeric(a)), f = 4)
}

## ---- lectura ----
# ==== lectura de los cuadros del BCR ====
leer_hoja <- function(ruta) {
  x <- readxl::read_excel(ruta, col_names = FALSE, col_types = "list", .name_repair = "minimal")
  lab <- vapply(x[[1]], function(z) if (is.null(z) || length(z) == 0 || is.na(z[[1]])) NA_character_ else trimws(as.character(z)), "")
  list(x = x, lab = lab)
}
fila_num <- function(h, i) {
  v <- vapply(h$x[i, -1], function(z) { z <- z[[1]]; if (is.null(z) || length(z) == 0) NA_real_ else suppressWarnings(as.numeric(z)) }, 0)
  v[!is.na(v)]
}
leer_pib <- function(ruta) {                         # PIB total, enfoque de la producción
  h <- leer_hoja(ruta)
  i <- which(grepl("producto interno bruto", tolower(h$lab)))[1]
  serie(fila_num(h, i), per_q(2005, 1), 4)
}
leer_ivae <- function(ruta, fila_patron = "^1 IVAE") {
  h <- leer_hoja(ruta)
  i <- which(grepl(fila_patron, h$lab))[1]
  serie(fila_num(h, i), per_m(2005, 1), 12)
}
leer_l3 <- function(ruta) {
  d <- utils::read.csv(ruta, stringsAsFactors = FALSE)
  p <- d$periodo; a <- as.integer(substr(p, 1, 4))
  if (grepl("-M", p[1])) structure(data.frame(t = per_m(a, as.integer(sub(".*-M", "", p))), v = as.numeric(d$valor)), f = 12)
  else structure(data.frame(t = per_q(a, as.integer(sub(".*-Q", "", p))), v = as.numeric(d$valor)), f = 4)
}
leer_ut_reporte <- function(ruta, ut_sie) {          # reporte de la UT (CSV del formulario web)
  u <- utils::read.csv(ruta, header = FALSE, skip = 5, stringsAsFactors = FALSE, encoding = "UTF-8")
  meses <- c("Enero","Febrero","Marzo","Abril","Mayo","Junio","Julio","Agosto","Septiembre","Octubre","Noviembre","Diciembre")
  u <- u[u[[1]] %in% meses, ]
  un <- serie(as.numeric(u[[4]]), per_m(2026, 1), 12)
  comun <- un$t[un$t <= max(ut_sie$t)]
  stopifnot("La UT revisó meses ya publicados" = max(abs(valor(un, comun) - valor(ut_sie, comun))) < 1e-9)
  structure(rbind(ut_sie, un[un$t > max(ut_sie$t), ]), f = 12)
}

## ---- ar_bic ----
# ==== AR(p) por BIC con exclusión de 2020-2021 ====
# y: serie sin NA. Estima en muestra común para p = 0..pmax, excluye filas cuyo
# y_t o alguno de sus rezagos cae en 2020-2021, elige p por BIC y pronostica h
# pasos de forma iterada.
ar_bic <- function(y, pmax, h) {
  f <- frec(y)
  X <- sapply(0:pmax, function(k) valor(y, y$t - k)); colnames(X) <- paste0("L", 0:pmax)
  ok <- stats::complete.cases(X)
  for (k in 0:pmax) ok <- ok & valido(y$t - k, f)
  X <- as.data.frame(X[ok, , drop = FALSE])
  best <- NULL
  for (p in 0:pmax) {
    fo <- if (p == 0) L0 ~ 1 else stats::as.formula(paste("L0 ~", paste0("L", 1:p, collapse = " + ")))
    m <- stats::lm(fo, data = X)
    b <- stats::BIC(m)
    if (is.null(best) || b < best$bic) best <- list(bic = b, p = p, coef = stats::coef(m))
  }
  hist <- y$v; out <- numeric(h)
  for (i in seq_len(h)) {
    fc <- best$coef[[1]]
    if (best$p > 0) for (k in 1:best$p) fc <- fc + best$coef[[k + 1]] * hist[length(hist) - k + 1]
    out[i] <- fc; hist <- c(hist, fc)
  }
  list(f = out, p = best$p)
}

## ---- completar ----
# Extiende una serie mensual hasta el período 'tmax' (modo "dlog" o "yoy")
completar <- function(s, tmax, modo) {
  h <- tmax - max(s$t)
  if (h <= 0) return(hasta(s, tmax))
  nuevos <- max(s$t) + seq_len(h)
  if (modo == "dlog") {
    fc <- ar_bic(dlog(s, 1), 6, h)$f
    lv <- log(s$v[nrow(s)]) + cumsum(fc)
  } else {
    fc <- ar_bic(dlog(s, 12), 6, h)$f
    full <- data.frame(t = s$t, v = log(s$v)); lv <- numeric(h)
    for (i in seq_len(h)) { val <- valor(full, nuevos[i] - 12) + fc[i]; full <- rbind(full, data.frame(t = nuevos[i], v = val)); lv[i] <- val }
  }
  structure(rbind(s, data.frame(t = nuevos, v = exp(lv))), f = 12)
}

## ---- mco ----
# ==== MCO trimestral excluyendo 2020-2021 ====
# y: serie trimestral; X: data.frame con columna t y regresores
mco <- function(y, X) {
  d <- merge(data.frame(t = y$t, y = y$v), X, by = "t")
  d <- d[stats::complete.cases(d) & valido(d$t, 4), ]
  stats::lm(y ~ ., data = d[, -1, drop = FALSE])
}
como_df <- function(s, nombre) { d <- data.frame(t = s$t, v = s$v); names(d)[2] <- nombre; d }

## ---- puente_qq ----
# ==== modelos del PIB ====
puente_qq <- function(sa, ivq, fut) {
  x <- dlog(ivq, 1)
  m <- mco(dlog(sa, 1), como_df(x, "iv"))
  g <- stats::coef(m)[["(Intercept)"]] + stats::coef(m)[["iv"]] * valor(x, fut)
  list(lv = exp(log(sa$v[nrow(sa)]) + cumsum(g)), base = "SA", modelo = m)
}
## ---- puente_yoy ----
puente_yoy <- function(nsa, X, fut) {          # X: data.frame(t, regresores interanuales)
  y <- dlog(nsa, 4)
  Z <- merge(X, data.frame(t = y$t + 1L, ylag = y$v), by = "t", all.x = TRUE)
  m <- mco(y, Z)
  b <- stats::coef(m); yy <- y; lv <- numeric(length(fut))
  for (i in seq_along(fut)) {
    q <- fut[i]; z <- Z[Z$t == q, ]; z$ylag <- valor(yy, q - 1)
    fc <- b[["(Intercept)"]] + sum(b[-1] * unlist(z[names(b)[-1]]))
    yy <- structure(rbind(yy, data.frame(t = q, v = fc)), f = 4)
    lv[i] <- log(valor(nsa, q - 4)) + fc
  }
  list(lv = exp(lv), base = "NSA", modelo = m)
}
## ---- ar_pib ----
ar_pib <- function(sa, fut) {
  r <- ar_bic(dlog(sa, 1), 4, length(fut))
  list(lv = exp(log(sa$v[nrow(sa)]) + cumsum(r$f)), base = "SA", modelo = r$p)
}
## ---- rw_deriva ----
rw_deriva <- function(sa, fut) {
  g <- dlog(sa, 1); g <- g$v[valido(g$t, 4)]; g <- mean(utils::tail(g, 20))
  list(lv = exp(log(sa$v[nrow(sa)]) + g * seq_along(fut)), base = "SA", modelo = g)
}

## ---- nowcast ----
# ==== nowcast completo con la información de mediados de noviembre del año Y ====
nowcast <- function(Y, d, mes_ut = 10, detalle = FALSE, m_ivae = 8, m_rem = 9) {
  # m_ivae y m_rem: último mes del IVAE y de remesas/FOB conocido en el corte (mediados de noviembre: 8 y 9).
  qT2 <- per_q(Y, 2); fut <- qT2 + 1:2
  sa <- hasta(d$sa, qT2); nsa <- hasta(d$nsa, qT2)
  iv  <- completar(hasta(d$ivae, per_m(Y, m_ivae)), per_m(Y, 12), "dlog")
  rem <- completar(hasta(d$rem, per_m(Y, m_rem)), per_m(Y, 12), "yoy")
  fob <- completar(hasta(d$fob, per_m(Y, m_rem)), per_m(Y, 12), "yoy")
  ut  <- completar(hasta(d$ut, per_m(Y, mes_ut)), per_m(Y, 12), "yoy")
  ivq <- trim(iv)
  yoy <- function(s) dlog(trim(s), 4)
  yi <- yoy(iv)
  Xiv <- merge(como_df(yi, "iv"), data.frame(t = yi$t + 1L, iv_l1 = yi$v), by = "t", all.x = TRUE)
  Xm <- Reduce(function(a, b) merge(a, b, by = "t", all = TRUE),
               list(como_df(yi, "iv"), como_df(yoy(rem), "rem"), como_df(yoy(fob), "fob"), como_df(yoy(ut), "ut")))
  mods <- list(PUENTE_IVAE_QQ = puente_qq(sa, ivq, fut), PUENTE_IVAE_YOY = puente_yoy(nsa, Xiv, fut),
               PUENTE_MULTI = puente_yoy(nsa, Xm, fut), AR_BIC = ar_pib(sa, fut), RW_DERIVA = rw_deriva(sa, fut))
  res <- do.call(rbind, lapply(names(mods), function(nm) {
    r <- mods[[nm]]; h <- if (r$base == "SA") sa else nsa
    prev <- mean(valor(h, per_q(Y - 1, 1:4))); cur <- c(valor(h, per_q(Y, 1:2)), r$lv)
    data.frame(modelo = nm, base = r$base, T3 = r$lv[1], T4 = r$lv[2],
               g_anual = 100 * (mean(cur) / prev - 1),
               yoy_T3 = 100 * (r$lv[1] / valor(h, fut[1] - 4) - 1),
               yoy_T4 = 100 * (r$lv[2] / valor(h, fut[2] - 4) - 1))
  }))
  pu <- grepl("^PUENTE", res$modelo)
  res <- rbind(res, data.frame(modelo = "CENTRAL", base = "promedio puentes", T3 = NA, T4 = NA,
                               g_anual = mean(res$g_anual[pu]), yoy_T3 = mean(res$yoy_T3[pu]), yoy_T4 = mean(res$yoy_T4[pu])))
  if (detalle) return(list(res = res, modelos = mods, indicadores = list(ivae = iv, rem = rem, fob = fob, ut = ut)))
  res
}

## ---- crec_anual ----
# crecimiento anual observado (promedio de los 4 trimestres)
crec_anual <- function(s) {
  a <- tapply(s$v, anio(s$t, 4), function(z) if (length(z) == 4) mean(z) else NA)
  stats::setNames(100 * (a / c(NA, utils::head(a, -1)) - 1), names(a))
}

## ---- grupos_def ----
# ==== bloque sectorial ====
GRUPOS <- list(AGRO = "A", IPI = c("B","C","D","E"), CONSTRUCCION = "F", COMERCIO_TRANSP_ALOJ = c("G","H","I"),
               INFO_COM = "J", FINANCIERAS = "K", INMOBILIARIAS = "L", PROF_ADMIN_OTROS = c("M","N","R","S"),
               GOB_EDU_SALUD = c("O","P","Q"), IMPUESTOS = "IMP")
FILA_IVAE <- c(IMPUESTOS = "^1 IVAE", AGRO = "^2 ", IPI = "^3 ", CONSTRUCCION = "^4 ", COMERCIO_TRANSP_ALOJ = "^5 ",
               INFO_COM = "^6 ", FINANCIERAS = "^7 ", INMOBILIARIAS = "^8 ", PROF_ADMIN_OTROS = "^9 ", GOB_EDU_SALUD = "^10 ")

codigo_fila <- function(lab) {
  s <- sub("^[0-9.]+ ", "", lab)
  if (substr(s, 2, 2) == ".") return(substr(s, 1, 1))
  c(Valor = "VAB", Impuestos = "IMP", Producto = "PIB")[[strsplit(s, " ")[[1]][1]]]
}
# matriz trimestral de las 20 secciones + VAB + impuestos + PIB (columnas por código)
leer_secciones <- function(ruta) {
  h <- leer_hoja(ruta)
  i0 <- which(grepl("^2 A\\.", h$lab))[1]
  filas <- i0:(i0 + 21)
  M <- sapply(filas, function(i) fila_num(h, i))
  colnames(M) <- vapply(h$lab[filas], codigo_fila, "")
  data.frame(t = per_q(2005, 1) + seq_len(nrow(M)) - 1L, M, check.names = FALSE)
}
## ---- encadenar ----
# índice encadenado con solapamiento anual y pesos nominales del año anterior
encadenar <- function(idx, nom, comps) {
  yr <- anio(idx$t, 4); yrs <- sort(unique(yr)); out <- numeric(0); tt <- integer(0)
  for (k in seq_along(yrs)) {
    Y <- yrs[k]; q <- idx[yr == Y, comps, drop = FALSE]
    Yw <- if (k == 1) Y else Y - 1
    w <- colMeans(nom[anio(nom$t, 4) == Yw, comps, drop = FALSE])
    base <- colMeans(idx[yr == Yw, comps, drop = FALSE])
    rel <- as.numeric(as.matrix(q) %*% (w / base)) / sum(w)
    val <- if (k == 1) rel * 100 else rel * mean(out[anio(tt, 4) == Y - 1])
    out <- c(out, val); tt <- c(tt, idx$t[yr == Y])
  }
  structure(data.frame(t = tt, v = out), f = 4)
}
## ---- grupos ----
grupos <- function(SA, NOM) {
  gidx <- data.frame(t = SA$t); gnom <- data.frame(t = NOM$t)
  for (g in names(GRUPOS)) { gidx[[g]] <- encadenar(SA, NOM, GRUPOS[[g]])$v; gnom[[g]] <- rowSums(NOM[, GRUPOS[[g]], drop = FALSE]) }
  list(idx = gidx, nom = gnom)
}
leer_ivae_sect <- function(ruta) lapply(FILA_IVAE, function(pt) leer_ivae(ruta, pt))

## ---- nowcast_sect ----
nowcast_sect <- function(Y, G, ivs, m_ivae = 8) {
  qT2 <- per_q(Y, 2); fut <- qT2 + 1:2
  gidx <- G$idx[G$idx$t <= qT2, ]; res <- list(); coefs <- list()
  for (met in c("PUENTE_SECT", "AR_SECT")) {
    nuevas <- data.frame(t = fut)
    for (g in names(GRUPOS)) {
      sg <- structure(data.frame(t = gidx$t, v = gidx[[g]]), f = 4)
      if (met == "PUENTE_SECT") {
        ivq <- trim(completar(hasta(ivs[[g]], per_m(Y, m_ivae)), per_m(Y, 12), "dlog")); x <- dlog(ivq, 1)
        m <- mco(dlog(sg, 1), como_df(x, "iv")); b <- stats::coef(m)
        gq <- b[["(Intercept)"]] + b[["iv"]] * valor(x, fut)
        coefs[[g]] <- data.frame(grupo = g, b = b[["iv"]], t = summary(m)$coefficients["iv", "t value"], R2 = summary(m)$r.squared, n = stats::nobs(m))
      } else gq <- ar_bic(dlog(sg, 1), 4, 2)$f
      nuevas[[g]] <- exp(log(sg$v[nrow(sg)]) + cumsum(gq))
    }
    ext <- rbind(gidx, nuevas)
    pib <- encadenar(ext, G$nom, names(GRUPOS))
    w <- colMeans(G$nom[anio(G$nom$t, 4) == Y - 1, names(GRUPOS)]); w <- w / sum(w)
    yr <- anio(ext$t, 4); filas <- list()
    for (g in names(GRUPOS)) {
      v <- ext[[g]]; at <- function(q) v[match(q, ext$t)]
      ga <- 100 * (mean(v[yr == Y]) / mean(v[yr == Y - 1]) - 1)
      filas[[g]] <- data.frame(modelo = met, grupo = g, peso = w[[g]], g_anual = ga, contrib = w[[g]] * ga,
        yoy_T3 = 100 * (at(fut[1]) / at(fut[1] - 4) - 1), yoy_T4 = 100 * (at(fut[2]) / at(fut[2] - 4) - 1),
        qq_T3 = 100 * (at(fut[1]) / at(qT2) - 1), qq_T4 = 100 * (at(fut[2]) / at(fut[1]) - 1))
    }
    filas <- do.call(rbind, filas)
    pa <- function(q) valor(pib, q); yp <- anio(pib$t, 4)
    filas <- rbind(filas, data.frame(modelo = met, grupo = "PIB", peso = 1,
      g_anual = 100 * (mean(pib$v[yp == Y]) / mean(pib$v[yp == Y - 1]) - 1), contrib = sum(filas$contrib),
      yoy_T3 = 100 * (pa(fut[1]) / pa(fut[1] - 4) - 1), yoy_T4 = 100 * (pa(fut[2]) / pa(fut[2] - 4) - 1),
      qq_T3 = 100 * (pa(fut[1]) / pa(qT2) - 1), qq_T4 = 100 * (pa(fut[2]) / pa(fut[1]) - 1)))
    res[[met]] <- filas
  }
  list(res = do.call(rbind, res), coefs = do.call(rbind, coefs))
}
