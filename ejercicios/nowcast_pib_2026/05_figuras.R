# 05. Figuras del informe para público general (punto decimal, serie
# desestacionalizada del BCR para las tasas trimestrales).
source("config.R", encoding = "UTF-8"); source("R/graficos.R", encoding = "UTF-8")
library(ggplot2)
registrar_inter()
dir.create(DIR_FIG, recursive = TRUE, showWarnings = FALSE)
d <- cargar_datos()
ag <- utils::read.csv(file.path(DIR_RES, "agregado_2026.csv")); ic <- utils::read.csv(file.path(DIR_RES, "intervalo_2026.csv"))
cen <- ag[ag$modelo == "CENTRAL", ]
num <- function(x, dig = 1) gsub("-", "\u2212", formatC(x, format = "f", digits = dig))
tema <- theme_minimal(base_family = fuente(), base_size = 9) +
  theme(panel.grid = element_blank(), axis.line.x = element_line(colour = "grey50", linewidth = .3),
        plot.title = element_text(size = 9, hjust = 0, margin = margin(b = 6)), plot.title.position = "plot",
        axis.text = element_text(size = 7.5, colour = "grey20"), axis.title = element_text(size = 8.5), legend.position = "none")

# ---- Figura 1 --------------------------------------------------------------
ga <- crec_anual(d$sa)
an <- data.frame(anio = 2015:2026, g = c(ga[as.character(2015:2025)], cen$g_anual), tipo = c(rep("obs", 11), "est"))
an$x <- factor(an$anio, labels = c(sprintf("'%02d", 15:25), "2026\nest."))
p1 <- ggplot(an, aes(x, g, fill = tipo)) + geom_col(width = .7) + geom_hline(yintercept = 0, colour = "grey50", linewidth = .3) +
  geom_errorbar(data = an[an$tipo == "est", ], aes(ymin = ic$ic90_inf, ymax = ic$ic90_sup), width = .25, colour = "grey25") +
  geom_text(data = an[an$tipo == "obs", ], aes(label = num(g), vjust = ifelse(g >= 0, -0.4, 1.4)), size = 2.6, family = fuente()) +
  geom_text(data = an[an$tipo == "est", ], aes(y = ic$ic90_sup, label = num(g)), vjust = -0.4, size = 3.2, colour = COL$est, family = fuente("Bold")) +
  annotate("text", x = 6.45, y = ga[["2020"]], label = "pandemia", hjust = 0, size = 2.4, colour = "grey35", family = fuente()) +
  annotate("text", x = 7.45, y = ga[["2021"]], label = "rebote", hjust = 0, size = 2.4, colour = "grey35", family = fuente()) +
  scale_fill_manual(values = c(obs = COL$obs, est = COL$est)) + scale_y_continuous(limits = c(-11, 15.5)) +
  labs(title = "Cada año: 2026 crecería 4.5 %,\nel mayor ritmo desde 2015 sin contar 2021", x = NULL, y = "Crecimiento del PIB real (%)") + tema +
  theme(axis.text.x = element_text(colour = c(rep("grey20", 11), COL$est), face = c(rep("plain", 11), "bold")))

ysa <- dlog(d$sa, 4); qs <- per_q(2025, 1):per_q(2026, 4)
tr <- data.frame(x = seq_along(qs), g = c(100 * (exp(valor(ysa, qs[1:6])) - 1), cen$yoy_T3, cen$yoy_T4), tipo = c(rep("obs", 6), "est", "est"))
p2 <- ggplot(tr, aes(x, g, fill = tipo)) + geom_col(width = .7) +
  geom_text(data = tr[tr$tipo == "obs", ], aes(label = num(g)), vjust = -0.4, size = 2.6, family = fuente()) +
  geom_text(data = tr[tr$tipo == "est", ], aes(label = num(g)), vjust = -0.4, size = 2.6, colour = COL$est, family = fuente("Bold")) +
  annotate("text", x = c(2.5, 6.5), y = -1.45, label = c("2025", "2026"), size = 2.8, family = fuente()) +
  scale_fill_manual(values = c(obs = COL$obs, est = COL$est)) +
  scale_x_continuous(breaks = 1:8, labels = rep(c("Ene-\nMar", "Abr-\nJun", "Jul-\nSep", "Oct-\nDic"), 2), expand = expansion(add = .5)) +
  coord_cartesian(ylim = c(0, 6.6), clip = "off") +
  labs(title = "Cada trimestre: los dos últimos\nde 2026 aún son estimaciones", x = NULL, y = "Crecimiento frente al mismo\ntrimestre del año anterior (%)") +
  tema + theme(plot.margin = margin(5, 5, 16, 5))

leyenda <- grid::grobTree(
  grid::rectGrob(x = .17, y = .5, width = .022, height = .35, gp = grid::gpar(fill = COL$obs, col = NA)),
  grid::textGrob("Dato publicado por el BCR", x = .19, y = .5, hjust = 0, gp = grid::gpar(fontfamily = fuente(), fontsize = 7.5)),
  grid::rectGrob(x = .42, y = .5, width = .022, height = .35, gp = grid::gpar(fill = COL$est, col = NA)),
  grid::textGrob("Estimación del INVE (la línea vertical muestra el rango probable)", x = .44, y = .5, hjust = 0, gp = grid::gpar(fontfamily = fuente(), fontsize = 7.5)))
ragg::agg_png(file.path(DIR_FIG, "fig1_publico.png"), width = 7.5, height = 3.6, units = "in", res = 250, background = "white")
grid::grid.newpage()
lay <- grid::grid.layout(2, 2, widths = grid::unit(c(1.35, 1), "null"), heights = grid::unit(c(1, .12), "null"))
grid::pushViewport(grid::viewport(layout = lay))
print(p1, vp = grid::viewport(layout.pos.row = 1, layout.pos.col = 1))
print(p2, vp = grid::viewport(layout.pos.row = 1, layout.pos.col = 2))
grid::pushViewport(grid::viewport(layout.pos.row = 2, layout.pos.col = 1:2)); grid::grid.draw(leyenda)
invisible(dev.off())

# ---- Figura 2 --------------------------------------------------------------
NOMBRES <- c(CONSTRUCCION = "Construcción", GOB_EDU_SALUD = "Gobierno, educación y salud",
             COMERCIO_TRANSP_ALOJ = "Comercio, transporte,\nhoteles y restaurantes", IMPUESTOS = "Impuestos sobre productos,\nnetos de subsidios",
             IPI = "Industria, minería,\nelectricidad y agua", FINANCIERAS = "Bancos y seguros", INMOBILIARIAS = "Alquiler y venta\nde inmuebles",
             PROF_ADMIN_OTROS = "Servicios profesionales\ny otros servicios", INFO_COM = "Telecomunicaciones\ne informática", AGRO = "Agricultura, ganadería\ny pesca")
se <- utils::read.csv(file.path(DIR_RES, "sectorial_2026.csv")); se <- se[se$modelo == "PUENTE_SECT" & se$grupo != "PIB", ]
se$nombre <- factor(NOMBRES[se$grupo], levels = NOMBRES[se$grupo[order(se$contrib)]])
se$col <- ifelse(se$g_anual >= 0, "pos", "neg")
base2 <- tema + theme(axis.text.y = element_text(size = 7.5, colour = "grey10"), axis.line.x = element_blank(),
                      panel.grid = element_blank())
q1 <- ggplot(se, aes(g_anual, nombre, fill = col)) + geom_col(width = .65) + geom_vline(xintercept = 0, colour = "grey50", linewidth = .3) +
  geom_text(aes(label = paste(num(g_anual), "%"), hjust = ifelse(g_anual >= 0, -0.15, 1.15)), size = 2.6, family = fuente()) +
  scale_fill_manual(values = c(pos = COL$est, neg = COL$neg)) + scale_x_continuous(limits = c(-3.4, 11.2)) +
  labs(title = "Cuánto crece cada actividad", x = "Crecimiento estimado en 2026 (%)", y = NULL) + base2
q2 <- ggplot(se, aes(contrib, nombre, fill = col)) + geom_col(width = .65) + geom_vline(xintercept = 0, colour = "grey50", linewidth = .3) +
  geom_text(aes(x = pmax(contrib, 0), label = num(contrib, 2)), hjust = -0.15, size = 2.6, family = fuente()) +
  scale_fill_manual(values = c(pos = COL$est, neg = COL$neg)) + scale_x_continuous(limits = c(-0.1, 1)) +
  labs(title = sprintf("Cuánto aporta cada una al %s %% total", num(sum(se$contrib))), x = "Puntos que aporta al crecimiento total", y = NULL) +
  base2 + theme(axis.text.y = element_blank())
ragg::agg_png(file.path(DIR_FIG, "fig2_publico.png"), width = 7.5, height = 4.3, units = "in", res = 250, background = "white")
grid::grid.newpage()
lay <- grid::grid.layout(2, 2, widths = grid::unit(c(1.45, 1), "null"), heights = grid::unit(c(1, .07), "null"))
grid::pushViewport(grid::viewport(layout = lay))
print(q1, vp = grid::viewport(layout.pos.row = 1, layout.pos.col = 1))
print(q2, vp = grid::viewport(layout.pos.row = 1, layout.pos.col = 2))
grid::pushViewport(grid::viewport(layout.pos.row = 2, layout.pos.col = 1:2))
grid::grid.text("El aporte combina cuánto crece una actividad y cuánto pesa en la economía.", x = .99, hjust = 1,
                gp = grid::gpar(fontfamily = fuente(), fontsize = 7.5, col = "grey35"))
invisible(dev.off())
message(paste("Figuras guardadas en", DIR_FIG))
