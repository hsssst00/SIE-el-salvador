# Nowcast del PIB de El Salvador 2026 (ecuaciones puente)

Estimación del PIB de 2026-T3, pronóstico de 2026-T4 y crecimiento anual de 2026 (total y por sector) con tres
ecuaciones puente basadas en el IVAE y dos referencias sin indicadores. **Es un ejercicio aparte del SIE**: no forma
parte de las Fases 4 a 6, no es la prospectiva AP-2 (retirada el 2026-11-22) y no tiene ADR propio. Lee de L0 y de L3
una sola vez y escribe únicamente en esta carpeta.

Origen: el ejercicio se hizo el 2026-11-18 en Claude Science y el código quedó solo allí. Se recuperó del artefacto
`nowcast_2026_R.zip` (versión de las 11:23 del 2026-11-18) y se verificó: el corte original se reproduce con
**171 de 171 pruebas** contra la referencia en Python (`referencia_python.json`) y las cifras del informe.

## Cortes

Un corte fija los archivos de L0, la L3 de origen y el último mes conocido de cada indicador (`config.R`, lista
`CORTES`). El corte se elige con la variable de entorno `NOWCAST_CORTE`; sin ella, se usa el más reciente.

| Corte | PIB hasta | IVAE hasta | Remesas y FOB hasta | UT hasta | L3 de origen |
|---|---|---|---|---|---|
| `2026-11-15` (original) | 2026-T2 | 2026-M08 | 2026-M09 | 2026-M10 | `data/conjuntos/corte_f6/L3_master` |
| `2026-12-01` | 2026-T2 | 2026-M09 | 2026-M10 | 2026-M10 | `data/L3_master` |

## Cómo correrlo

Desde esta carpeta, con R 4.6.1:

1. Una sola vez: `instalar_paquetes.R` (ver «Dependencias»).
2. Por corte: `Rscript 00_insumos.R`. Copia los insumos a `datos/<corte>/` y escribe
   `datos/manifiesto_insumos_<corte>.csv` con el sha256 de cada uno.
3. `Rscript run_all.R`. Tarda unos 15 s. Escribe en `resultados/<corte>/` y `figuras/<corte>/`.

Ejemplo: `NOWCAST_CORTE=2026-11-15 Rscript run_all.R`. Para el corte original corre también `99_verificar.R`
(171 pruebas). Para cortes nuevos no hay referencia externa, así que ese paso se omite.

`datos/` no se versiona (ADR-008: L0 no se redistribuye); solo los manifiestos con sus huellas. El reporte de la UT
(`datos/UT_demanda_total_2026_2026-11-15.csv`) se bajó a mano el 2026-11-15 y tampoco se versiona.

## Resultados

| Modelo | g 2026, 15-nov (%) | g 2026, 1-dic (%) | Interanual T3, 1-dic (%) | Interanual T4, 1-dic (%) |
|---|---:|---:|---:|---:|
| Puente IVAE, variación trimestral | 4.43 | 4.54 | 4.36 | 4.01 |
| Puente IVAE, variación interanual | 4.30 | 4.42 | 4.40 | 3.54 |
| Puente IVAE, remesas, exportaciones y electricidad | 4.70 | 4.80 | 5.32 | 4.09 |
| AR(p) por BIC (sin indicadores) | 4.48 | 4.48 | 4.26 | 3.86 |
| Paseo aleatorio con deriva (sin indicadores) | 4.68 | 4.68 | 4.53 | 4.39 |
| **Estimación central (promedio de los tres puentes)** | **4.48** | **4.59** | **4.69** | **3.88** |

- Intervalo de 90 % de la central: 3.90 % a 5.06 % (15-nov) y **3.99 % a 5.19 %** (1-dic). Error típico histórico:
  0.35 y 0.36 pp.
- Suma de puentes sectoriales (contraste): 4.47 % (15-nov) y 4.57 % (1-dic).
- Las referencias sin indicadores no cambian entre cortes porque el PIB no tiene dato nuevo (último, 2026-T2).
- La central sube 0.11 pp: viene del IVAE de septiembre (135.6, frente a 135.1 en agosto), de las remesas de octubre
  y de las exportaciones de octubre.
- Evolución en tiempo real del puente IVAE (promedio de los dos puentes del IVAE, `04_tiempo_real.R`): 4.26 %
  (fines de agosto), 4.36 % (inicios de octubre), 4.37 % (mediados de noviembre) y 4.48 % (inicios de diciembre).

## Qué cambió respecto del ejercicio original

Cambios de código, todos para poder correr más de un corte sin pisar resultados:

- `config.R`: lista `CORTES` y carpetas `datos/`, `resultados/` y `figuras/` por corte.
- `nowcast()` y `nowcast_sect()` reciben el último mes conocido del IVAE y de remesas/FOB (`m_ivae`, `m_rem`). Antes
  estaban fijos en agosto y septiembre. Los valores por defecto conservan el comportamiento original.
- `00_insumos.R` toma L0 de `data/L0_raw` y L3 de la ruta que declara el corte, y escribe un manifiesto por corte.
- `04_tiempo_real.R` agrega el momento «Inicios de diciembre».
- `99_verificar.R` y `run_all.R` solo verifican el corte original.

Los resultados del corte original se conservan en `resultados/2026-11-15/` y `figuras/2026-11-15/`.

## Supuestos del corte 2026-12-01 (delegada al agente; se puede reabrir)

1. **Conjunto de información de la evaluación.** El anexo original dice que la evaluación en pseudo-tiempo real
   «replica el conjunto de información de mediados de noviembre en diez años». Para el corte de diciembre se
   replica, en cada año, el conjunto del propio corte (IVAE hasta septiembre, remesas y FOB hasta octubre). Por eso el
   error típico cambia de 0.352 a 0.364. Sin este supuesto el intervalo no sería comparable con el nowcast.
2. **UT.** Se mantiene en octubre, con el reporte bajado el 2026-11-15. El de noviembre no llega hasta mediados de
   diciembre.
3. **IVAE revisado.** El vintage del 2026-12-01 revisó 18 meses ya publicados, con diferencias de hasta 0.3 puntos de
   índice. La estimación del corte de diciembre usa los valores revisados, no los del 2 de noviembre.
4. **Fecha de publicación.** Las capturas de IVAE, remesas y balanza comercial entraron con
   `fecha_publicacion = 2026-11-01` (la fuente las publicó en noviembre), y el archivo lleva fecha de captura
   2026-12-01.

## Límites que conviene leer

- **Pseudo-tiempo real con datos finales:** los errores históricos son un límite inferior del error real, porque se
  usan los datos finales publicados y no los vintages de cada fecha (ver el anexo, «Evaluación histórica»).
- **Diez años de evaluación:** las diferencias de error entre modelos agregados no son estadísticamente distinguibles.
- **El PIB de 2026-T3 aún no está publicado.** Cuando el BCR lo publique, el origen pasa a 2026-T3 y el nowcast de
  2026-T4 deja de ser un pronóstico a dos pasos. Se añade un corte nuevo en `CORTES`.
- **No es preregistrado.** A diferencia de AP-2, el ejercicio se fijó antes de ver los resultados solo por la
  declaración del anexo, sin congelamiento en el repo. No se lee como evidencia confirmatoria.

## Dependencias

Además de lo que ya declara `DESCRIPTION` (por ejemplo `readxl`, `jsonlite`), el ejercicio usa `ggplot2`, `ragg`,
`systemfonts`, `openssl`, `openxlsx` y `zip`. **No están declaradas en `DESCRIPTION` ni se registraron en
`renv.lock`**: `.renvignore` excluye `ejercicios/` para que `renv` no las agregue sin decisión explícita (ADR-009
cierra el stack). `openxlsx` y `zip` solo hacen falta para `06_hoja_calculo.R`; si falta `openxlsx`, `run_all.R`
omite ese paso.

## Contenido

| Archivo | Qué hace |
|---|---|
| `config.R` | Cortes, rutas y carpetas por corte |
| `00_insumos.R` | Copia los insumos del corte y registra sha256 |
| `01_agregado.R` | Cinco modelos y estimación central |
| `02_evaluacion.R` | Evaluación en pseudo-tiempo real (2014-2019 y 2022-2025) e intervalo de 90 % |
| `03_sectorial.R` | Puentes por grupo de actividad y agregación encadenada |
| `04_tiempo_real.R` | Evolución de la estimación con la información de cada momento |
| `05_figuras.R` | Figuras 1 y 2 |
| `06_hoja_calculo.R` | Libro de Excel con pesos y aportes (requiere `openxlsx`) |
| `99_verificar.R` | Verificación contra la referencia del corte original |
| `R/` | Funciones de modelos, lectura y estilo de gráficos |
| `anexo_tecnico.qmd` | Documentación del método. **Describe el corte del 15-nov**; no se actualizó al de diciembre |
