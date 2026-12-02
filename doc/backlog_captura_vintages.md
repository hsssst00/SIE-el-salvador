# Backlog de captura de vintages

Registro operativo de la **captura prospectiva** que ADR-007 declara compromiso firme. Cada vez
que `scripts/verificar_l0.R` (el monitor en vivo, `make raw` / `make raw-api`) reporta un
`CAMBIO` o un `ERROR`, se asienta acá: qué publicación, cuándo se detectó, y qué se hizo.

**No es un entregable de Fase 2 que se cierre.** Es un registro permanente: sigue vivo en
Fase 3 y más allá, al ritmo real de publicación de cada fuente.

## Reglas

- Un `CAMBIO` significa que la fuente publicó un vintage nuevo. **No es un defecto de L0** — el
  archivo archivado sigue siendo el vintage que era (ver ADR-007, nota del 2026-09-09). Desde el
  2026-09-09 `verificar_l0.R` no aborta ante un `CAMBIO`: lo reporta y `make raw` sale 0. Solo un
  `ERROR` hace fallar `make raw`.
- Capturar una entrada pendiente es un acto deliberado vía `descargar_*()` de
  `src/adquisicion/`, al ritmo de publicación de la fuente (trimestral para el PIB, mensual
  para la mayoría del BCR y los índices de precios de commodities del FMI, etc.). **Nunca en
  bucle** (regla 9 de `CLAUDE.md`).
- Que una entrada quede pendiente un tiempo no bloquea ninguna fase. Lo que bloquearía sería
  capturar de forma exhaustiva o repetida.
- Al capturar, `registrar_descarga()` escribe la fila nueva en `manifiesto.csv` y
  `08_vintages.csv` con su propia `fecha_descarga`; se marca acá la entrada como capturada con
  el `vintage_id` resultante.
- Un `ERROR` no es un `CAMBIO`: la fuente no respondió o respondió algo inesperado. Se examina
  antes de concluir nada (¿fuente caída?, ¿falta credencial?, ¿cambió la estructura? — esto
  último es hallazgo de `doc/bitacora_fuentes_fragiles.md`, no de este backlog).

## Entradas

15 `CAMBIO` detectados en la corrida completa de `make raw` que certificó el cierre de Fase 2
(máquina de Harold, L0 completa, 2026-09-09; salida en `doc/evidencia_cierre_fase2.txt`).
Captura original entre el 2026-08-25 y el 2026-08-28. Todas son series de **frecuencia
mensual** con un mes nuevo publicado en las ~2 semanas transcurridas — cero sorpresas (ver
nota de grupo abajo). El set coincide exactamente con el de la corrida previa del mismo día.

| Publicación | Detectado | Estado | Acción | Capturado |
|---|---|---|---|---|
| `BCR.BALANZA_COMERCIAL` | 2026-09-09 | `CAMBIO` | Capturado | `BCR.BALANZA_COMERCIAL.v2026-09` (2026-10-01) |
| `BCR.GOBIERNO_CENTRAL_CONSOLIDADO` | 2026-09-09 | `CAMBIO` | Capturado | `BCR.GOBIERNO_CENTRAL_CONSOLIDADO.v2026-09` (2026-10-02) |
| `BCR.INDICES_PRECIOS_COMERCIO_EXTERIOR` | 2026-09-09 | `CAMBIO` | Capturado | `BCR.INDICES_PRECIOS_COMERCIO_EXTERIOR.v2026-09` (2026-10-01) |
| `BCR.ISI` | 2026-09-09 | `CAMBIO` | Capturado | `BCR.ISI.v2026-09` (2026-10-02) |
| `BCR.ITCER` | 2026-09-09 | `CAMBIO` | Capturado | `BCR.ITCER.v2026-09` (2026-10-01) |
| `BCR.IVAE.VIGENTE` | 2026-09-09 | `CAMBIO` | Capturado | `BCR.IVAE.VIGENTE.v2026-09` (2026-10-01) |
| `BCR.PANORAMA_BANCO_CENTRAL` | 2026-09-09 | `CAMBIO` | Capturado | `BCR.PANORAMA_BANCO_CENTRAL.v2026-09` (2026-10-02) |
| `BCR.PANORAMA_SOCIEDADES_DEPOSITO` | 2026-09-09 | `CAMBIO` | Capturado | `BCR.PANORAMA_SOCIEDADES_DEPOSITO.v2026-09` (2026-10-02) |
| `BCR.RESERVAS_INTERNACIONALES_NETAS` | 2026-09-09 | `CAMBIO` | Capturado | `BCR.RESERVAS_INTERNACIONALES_NETAS.v2026-09` (2026-10-02) |
| `BCR.SPNF_VIGENTE` | 2026-09-09 | `CAMBIO` | Capturado | `BCR.SPNF_VIGENTE.v2026-09` (2026-10-02) |
| `FRED.PAYEMS` | 2026-09-09 | `CAMBIO` | Pendiente de captura | — |
| `FRED.UNRATE` | 2026-09-09 | `CAMBIO` | Pendiente de captura | — |
| `FMI.PCPS.PALLFNF` | 2026-09-09 | `CAMBIO` | Pendiente de captura | — |
| `FMI.PCPS.PFOOD` | 2026-09-09 | `CAMBIO` | Pendiente de captura | — |
| `FMI.PCPS.POILAPSP` | 2026-09-09 | `CAMBIO` | Pendiente de captura | — |

El valor definitivo del vintage nuevo lo escribe `registrar_descarga()` en `manifiesto.csv` /
`08_vintages.csv` al capturarlo. `sha256_norm` **registrado → observado el 2026-09-09**
(prefijos; el detalle completo está en `doc/evidencia_cierre_fase2.txt`):

- `BCR.BALANZA_COMERCIAL`                `47d26c43…` → `94cb9e0e…`
- `BCR.GOBIERNO_CENTRAL_CONSOLIDADO`     `90269076…` → `8ac40917…`
- `BCR.INDICES_PRECIOS_COMERCIO_EXTERIOR` `012a9fcc…` → `0b697ddc…`
- `BCR.ISI`                              `8a98a0fa…` → `65386e49…`
- `BCR.ITCER`                            `34ce75cf…` → `5569f982…`
- `BCR.IVAE.VIGENTE`                     `72a6766f…` → `94159781…`
- `BCR.PANORAMA_BANCO_CENTRAL`           `4582fc9a…` → `19013c44…`
- `BCR.PANORAMA_SOCIEDADES_DEPOSITO`     `97b8daa0…` → `abd5f270…`
- `BCR.RESERVAS_INTERNACIONALES_NETAS`   `078ecdcd…` → `76502a0c…`
- `BCR.SPNF_VIGENTE`                     `925d2ecf…` → `5d713308…`
- `FRED.PAYEMS`                          `68dea9ce…` → `9d759f6b…`
- `FRED.UNRATE`                          `3c730395…` → `5de16554…`
- `FMI.PCPS.PALLFNF`                     `6d64a2cf…` → `f38ef529…`
- `FMI.PCPS.PFOOD`                       `0a5e5018…` → `cb0472cf…`
- `FMI.PCPS.POILAPSP`                    `a87c6118…` → `04d0f81b…`

### Notas por grupo

**Las 15, en conjunto (2026-09-09).** Todas mensuales; el corte de captura fue 25–28 de agosto y
la corrida de verificación 9 de septiembre, con un mes de publicación de por medio. Lo que **no**
cambió lo confirma: `BCR.PIB_T.*` (NSA/SA/NOMINAL) y `BCR.BALANZA_PAGOS_TRIMESTRAL` son
trimestrales sin trimestre nuevo; `BCR.IPI.VIGENTE`, `BCR.IPP`, `FRED.INDPRO`, `FRED.CPIAUCSL`,
`FRED.BEA_PIB_EEUU`, `BM.WDI.*`, `FMI.BOP`, `FMI.QNEA` son o trimestrales o mensuales cuya
próxima publicación aún no salió. Ninguna serie tiene fila en `03_series.csv` todavía (son de
las 25 publicaciones capturadas sin catalogar, hallazgo L6 de la auditoría de Fase 2), así que
ningún `CAMBIO` de esta tanda toca una variable ya admitida al proyecto.

**Ritmo de captura.** No hay urgencia de capturarlas todas de una: el BCR es la única fuente
donde un vintage no capturado es irrecuperable (ADR-007), y aun ahí la política es capturar al
ritmo de publicación, no en respuesta inmediata a cada `CAMBIO`. FRED y FMI son recuperables a
demanda. Se capturan cuando se catalogue una serie suya (Fase 3) o en la próxima ventana de
captura prospectiva, lo que ocurra primero.

## Nota del 2026-09-30 — corrección, vintages intermedios y procedimiento de las ventanas

Decisiones D1 y D2 de la nota de seguimiento del 2026-09-30 en `doc/adr/ADR-007-politica-vintages.md`.

### Corrección a la nota del 2026-09-09 (sin reescribirla)

La nota «Las 15, en conjunto (2026-09-09)» dice que ningún `CAMBIO` de esa tanda toca una variable
ya admitida al proyecto. Era cierto el 2026-09-09 y dejó de serlo el 2026-09-16, cuando
`catalogos/03_series.csv` admitió IVAE, remesas, FOB, IPP, ITCER e IPM. Hoy **4 de los 15 `CAMBIO`
pendientes alimentan L3**:

| Publicación con `CAMBIO` | Serie(s) de L3 que alimenta |
|---|---|
| `BCR.BALANZA_COMERCIAL` | `BCR.EXPORT_FOB.NOM.NSA.M` y `.Q` |
| `BCR.INDICES_PRECIOS_COMERCIO_EXTERIOR` | `BCR.IPM.IDX.NSA.M` y `.Q` |
| `BCR.ITCER` | `BCR.ITCER.IDX.NSA.M` y `.Q` |
| `BCR.IVAE.VIGENTE` | `BCR.IVAE.VOL.SA.M` y `.Q` |

Las otras once siguen sin fila en `03_series.csv`. La frase de «Ritmo de captura» («no hay urgencia
de capturarlas todas de una») sigue valiendo para ellas, no para estas cuatro. Que `BCR.IPP`
(capturada el 2026-08-26) y las dos que se recapturaron el 2026-09-16 (`BCR.REMESAS_FAMILIARES_MENSUAL`
y `ONEC.IPC.BASE_2009`) no figuren entre los 15 no las exime de la ventana mensual.

### Posible pérdida de vintages intermedios (hipótesis, no hecho)

El último vintage en L0 de esas cuatro se capturó entre el 2026-08-25 (`BCR.IVAE.VIGENTE`) y el
2026-08-26 (las otras tres), y el `CAMBIO` se detectó el 2026-09-09. El portal sirve en cada URL
solo el vintage vigente. Si el BCR ya reemplazó esos archivos más de una vez desde la captura, los
vintages publicados entre medio **se perdieron** y no hay cómo recuperarlos. No se sabe todavía
cuántos: la primera ventana lo verifica. Al capturar cada una, comparar el
`periodo_referencia_max` del vintage nuevo con el del último vintage en L0 (`08_vintages.csv`): si
avanzó más de un período, hay vintages intermedios no capturados, y se asienta acá con la fecha y
la publicación. Si avanzó uno solo, no se perdió nada.

### Ventana mensual (BCR y demás publicaciones con `CAMBIO`)

Días 1 a 3 de cada mes. Una sola pasada: no se repite dentro de la ventana (regla 9).

1. `make raw`. Es local: usa navegador headless y sale a la red. El paso offline va primero y debe
   pasar. El resultado trae los `CAMBIO` con un bloque copiable para la tabla de arriba, y
   `MANUAL_PENDIENTE` para UT (ver la ventana trimestral).
2. Por cada `CAMBIO`, capturar con su `descargar_*()` de `src/adquisicion/`, pasando
   `fecha_publicacion` como `AAAA-MM-01` del mes de publicación conocido de la fuente (convención de
   `src/adquisicion/bcr.R`; ante duda manda `doc/calendario_divulgacion_bcr.csv`). Si el
   `vintage_id` resultante ya existe, `registrar_descarga()` se detiene: no se fuerza, se avisa.
3. Para las cuatro publicaciones de la tabla de arriba, hacer además la comprobación de vintages
   intermedios (sección anterior).
4. `make raw` otra vez. Lo capturado debe salir `PASS`; lo que siga en `CAMBIO` es una publicación
   que se movió durante la ventana, y se deja para la siguiente.
5. Marcar cada entrada capturada en la tabla de «Entradas» con su `vintage_id`, como dicen las
   reglas de arriba, y registrar las nuevas con el bloque copiable.
6. `make master` y `make test` si algo capturado alimenta L3. Commitear `manifiesto.csv` y
   `08_vintages.csv`; los archivos de L0 no se versionan (ADR-008).

### Captura posterior a la publicación, fuera de la ventana (ADR-007 D3)

Complementa a la ventana mensual; no la reemplaza. Solo publicaciones BCR `vista-serie`, a mano y
una a la vez (regla 9).

1. `make raw-rapido`. Interesa solo lo que salga `NUEVO_PERIODO`.
2. Confirmar las tres condiciones de D3: (a) el `NUEVO_PERIODO` de ese paso; (b) el calendario
   (`doc/calendario_divulgacion_bcr.csv`) anuncia la publicación para hoy o antes; (c) es el primer
   vintage de ese `periodo_referencia_max`. Si falta una, no se captura: espera a la ventana.
3. Capturar con el `descargar_*()` de la publicación, `fecha_publicacion` = `AAAA-MM-01` del mes de
   publicación según el calendario. Si el `vintage_id` ya existe, `registrar_descarga()` se detiene.
4. Comparar el `periodo_referencia_max` nuevo con el previo (vintages intermedios) y
   `verificar_l0_fisico.R`.
5. Anotar la captura acá (nota fechada) y commitear `manifiesto.csv` y `08_vintages.csv`. La ventana
   siguiente la verá como `PASS`.

### Ventana trimestral de UT (enero, abril, julio y octubre)

Captura manual: el robots.txt de ut.com.sv prohíbe el scraping y la regla 9 impide evadirlo.

1. `make raw`. UT figura como `MANUAL_PENDIENTE`, con los días desde la última captura y los años
   anteriores al actual que no llegan a diciembre.
2. Elegir los años a bajar: el año en curso, más todos los años anteriores que en L0 no llegan a
   diciembre. En la ventana de enero el año en curso no tiene datos y se omite; en las demás se
   baja siempre.
3. Bajar a mano un CSV por año desde el formulario de Reportes Estadísticos de UT (salida CSV).
4. Registrar cada archivo con `src/adquisicion/ut.R`. La función recibe el archivo ya bajado.
   Ver en su salida cuál de los tres casos de la regla de identidad se dio: vintage nuevo, fecha de
   captura por colisión, o idéntico al último del año (no se registra). «Idéntico» se juzga por
   los meses y valores GWH, no por el hash del archivo: cada descarga trae su propia hora de
   reporte, y el hash cambiaría aunque los datos no.
5. `make raw` otra vez: UT sigue como `MANUAL_PENDIENTE` (nunca pasa a `PASS`, no se verifica en
   vivo). Si se registró algo, con 0 días desde la última captura; si todo salió sin cambios no hay
   fila nueva y los días siguen contando desde la última captura registrada. Sin años anteriores
   sin diciembre; si alguno queda, ese año quedó incompleto: o UT aún no publicó los meses que
   faltan, y se retoma en la ventana siguiente, o el archivo se bajó mal, y se revisa.
6. `make master` y `make test`. La L3 de UT se detiene si un año anterior al máximo no trae 12 meses.
7. Si entró el primer archivo de un año nuevo, actualizar `fin` de `UT.DEMANDA_ELEC.GWH.NSA.M` en
   `catalogos/03_series.csv`: `make trace` falla si los años con vintage en `08_vintages.csv` no
   cubren `inicio..fin`. Correr `make trace` y asentar la corrida en
   `doc/bitacora_verificaciones.md`, en el mismo commit (regla 8).
8. Commitear `manifiesto.csv` y `08_vintages.csv`. Límite declarado: una revisión de un año ya
   cerrado en L0 no se detecta.

Estado al 2026-10-02: el código del mecanismo de UT está en `main` (commit `c9dbf77`, 2026-09-30) y
el paso 4 ya se corrió una vez, en la ventana de octubre (ver la nota del 2026-10-02 más abajo y la
nota de seguimiento del 2026-10-02 de ADR-007). La advertencia del 2026-09-30 («no correr el paso 4»)
quedó superada.

## Nota del 2026-10-02 — ventana de octubre

Primera ventana mensual con el procedimiento de arriba. `make raw` completo en dos pasadas, ambas
el 2026-10-02 (salida de cada una en la sesión; el verificador de celda no se usó, así que no hay
entrada en `doc/bitacora_verificaciones.md`). Antes, el 2026-10-01, se capturaron 9 series BCR
(commit `1c08c66`).

**Parte BCR.** Integridad física 71/71 y 18 publicaciones en vivo: 16 `PASS`, 2 `CAMBIO`
(`BCR.BALANZA_PAGOS_TRIMESTRAL` e `BCR.IPI.VIGENTE`), 0 `ERROR`. Las dos se capturaron ese mismo
día (commit `7c460bc`). Con la captura del 2026-10-01 y esta, **las 10 publicaciones BCR de la tabla
de «Entradas» quedan capturadas** (columna «Capturado»), y las cuatro que alimentan L3 también.

**Parte API.** 12 publicaciones en vivo: 4 `PASS` (`BM.WDI.BX_TRF_PWKR_CD_DT`,
`BM.WDI.NY_GDP_MKTP_KD`, `FMI.BOP`, `FMI.QNEA`), 8 `CAMBIO`, 0 `ERROR`. Siguen **pendientes de
captura**, con el `sha256_norm` observado el 2026-10-02:

| Publicación | Detectado | Estado | Acción | Capturado |
|---|---|---|---|---|
| `FMI.PCPS.PALLFNF` | 2026-10-02 | `CAMBIO` (en la tabla de arriba desde el 2026-09-09) | Pendiente de captura | — |
| `FMI.PCPS.PFOOD` | 2026-10-02 | `CAMBIO` (ídem) | Pendiente de captura | — |
| `FMI.PCPS.POILAPSP` | 2026-10-02 | `CAMBIO` (ídem) | Pendiente de captura | — |
| `FRED.PAYEMS` | 2026-10-02 | `CAMBIO` (ídem) | Pendiente de captura | — |
| `FRED.UNRATE` | 2026-10-02 | `CAMBIO` (ídem) | Pendiente de captura | — |
| `FRED.BEA_PIB_EEUU` | 2026-10-02 | `CAMBIO` | Pendiente de captura | — |
| `FRED.CPIAUCSL` | 2026-10-02 | `CAMBIO` | Pendiente de captura | — |
| `FRED.INDPRO` | 2026-10-02 | `CAMBIO` | Pendiente de captura | — |

Detalle del 2026-10-02 (prefijos; registrado → observado; el registrado es el de L0 hoy):

- `FMI.PCPS.PALLFNF` `6d64a2cf…` → `f38ef529…`; `FMI.PCPS.PFOOD` `0a5e5018…` → `cb0472cf…`;
  `FMI.PCPS.POILAPSP` `a87c6118…` → `04d0f81b…`
- `FRED.BEA_PIB_EEUU` `56593aeb…` → `918267df…`; `FRED.CPIAUCSL` `7c1540ad…` → `cb690091…`;
  `FRED.INDPRO` `36d66eb5…` → `f2b291c3…`
- `FRED.PAYEMS` `68dea9ce…` → `2ff38aab…` (el 2026-09-09 era `9d759f6b…`: la fuente se movió otra
  vez desde entonces); `FRED.UNRATE` `3c730395…` → `4627995a…` (el 2026-09-09 era `5de16554…`)

Sigue valiendo lo dicho en «Ritmo de captura»: FRED y FMI son recuperables a demanda; ninguna de
estas ocho tiene fila en `03_series.csv` (verificado el 2026-10-02: el catálogo no tiene ninguna serie de FRED ni FMI).

**UT (ventana trimestral de octubre).** Antes de la captura, `MANUAL_PENDIENTE` marcaba 37 días
desde la última captura registrada (2026-08-26) y ningún año anterior sin diciembre, así que solo
había que bajar 2026. Archivo de UT con «Fecha y hora del Reporte» 02/10/2026 1.12 PM, datos hasta
agosto. `registrar_ut_demanda_anual()` lo registró como vintage nuevo
`UT.DEMANDA_TOTAL_MENSUAL.v2026-08` (`fecha_publicacion` sintética 2026-08-31,
`periodo_referencia_max` 2026-M08, archivo `UT_demanda_total_2026_2026-10-02.csv`). Avanzó un solo
mes (M07 → M08): no se perdió ningún vintage intermedio. `ut_demanda_serie.R`: 296 filas (295 + el
mes nuevo), 2002-2026. `check_l0_integrity` 74 vintages consistentes, `verificar_l0_fisico` 74/74 y
`make test` 1054 PASS, 0 FAIL. No se corrió `make trace` (paso 7: no entró un año nuevo). El
verificador de celda no se usó, así que no hay entrada en `doc/bitacora_verificaciones.md`.

**Comprobación de vintages intermedios** (la hipótesis de arriba, ahora con datos): `periodo_
referencia_max` del vintage nuevo frente al último previo en `08_vintages.csv`.

| Publicación | Previo → nuevo | ¿Avanzó más de un período? |
|---|---|---|
| `BCR.IVAE.VIGENTE` | M05 → M07 | Sí: falta M06 |
| `BCR.INDICES_PRECIOS_COMERCIO_EXTERIOR` | M05 → M07 | Sí: falta M06 |
| `BCR.BALANZA_COMERCIAL` | M06 → M08 | Sí: falta M07 |
| `BCR.GOBIERNO_CENTRAL_CONSOLIDADO` | M06 → M08 | Sí: falta M07 |
| `BCR.PANORAMA_SOCIEDADES_DEPOSITO` | M06 → M08 | Sí: falta M07 |
| `BCR.SPNF_VIGENTE` | M06 → M08 | Sí: falta M07 |
| `BCR.ITCER`, `BCR.IPI.VIGENTE`, `BCR.ISI`, `BCR.IPP`, `BCR.PANORAMA_BANCO_CENTRAL`, `BCR.RESERVAS_INTERNACIONALES_NETAS`, `BCR.REMESAS_FAMILIARES_MENSUAL` | un período | No |
| `BCR.BALANZA_PAGOS_TRIMESTRAL`, `BCR.PIB_T.*` (NSA, SA, NOMINAL) | T1 → T2 | No |

Las seis primeras tienen al menos un período intermedio sin vintage propio en L0. Que el período
falte no prueba que el BCR haya publicado un vintage distinto en el medio (podría haber saltado de
un archivo al siguiente sin que el intermedio se sirviera), pero ya no es recuperable: el portal
sirve solo el vigente. Entre las seis, `BCR.IVAE.VIGENTE`, `BCR.BALANZA_COMERCIAL` y
`BCR.INDICES_PRECIOS_COMERCIO_EXTERIOR` alimentan L3.

**Herramienta nueva (2026-10-02).** `make raw-rapido` / `make raw-calendario`: precheck barato del
portal del BCR (calendario + sondeo del último período). No ve revisiones de valores de períodos
ya publicados, así que no sustituye al `make raw` del paso 1 ni al `PASS` del paso 4. Calendario de
ventanas: `doc/calendario_make_raw.md`.

## Nota del 2026-10-07 — captura posterior a la publicación (ADR-007 D3): Panorama del Banco Central M09

Primer uso de D3 (nota de seguimiento del 2026-10-07 en `doc/adr/ADR-007-politica-vintages.md`,
decisión de Harold: el SIE tiene que permanecer actualizado). `make raw-rapido` (2026-10-07) marcó
`NUEVO_PERIODO` en `BCR.PANORAMA_BANCO_CENTRAL`; las otras 17
publicaciones salieron `NO_TOCA` o `SIN_NUEVO`. Coincide con `doc/calendario_divulgacion_bcr.csv`
(Panorama del Banco Central, fila «Octubre», día 7 → período 2026-09). Capturada ese mismo día como
`BCR.PANORAMA_BANCO_CENTRAL.v2026-10` (`periodo_referencia_max` 2026-M09, `fecha_publicacion`
2026-10-01 por convención, archivo `BCR_panorama_banco_central_2026-10-07.xlsx`). Avanzó un solo
período (M08 → M09): no se perdió ningún vintage intermedio. `verificar_l0_fisico` 75/75.

Los dos primeros intentos de captura fallaron en la navegación y no escribieron nada (latencia del
portal frente al timeout por defecto de `chromote`; ver `doc/bitacora_fuentes_fragiles.md`, entrada
2026-10-07). No cuentan como pasada de la regla 9: la captura efectiva fue una sola.

## Nota del 2026-10-22 — capturas previas al congelamiento de Fase 6 (ADR-007 D3)

`make raw-rapido` (una pasada) marcó `NUEVO_PERIODO` en IPP, IPC de ONEC, IPI, ISI y RIN; el calendario anunciaba los
cinco para el 2026-10-07 o el 2026-10-09. Se capturaron solo los dos que usa el pipeline, una vez cada uno:
`BCR.IPP.v2026-10` y `ONEC.IPC.BASE_2009.v2026-10`, los dos hasta 2026-M09 (M08 → M09, sin vintages intermedios
perdidos). IPI, ISI y RIN quedan para la ventana de noviembre. ITCER salió `SIN_NUEVO`: el portal sigue en M07 pese
al anuncio del 2026-09-30.

FRED, fuera del portal del BCR: `FRED.BEA_PIB_EEUU.v2026-10` y `FRED.CPIAUCSL.v2026-10` (`realtime_start`
2026-10-21), una llamada cada una. `verificar_l0_fisico` 83/83. Crudos en el almacén privado de L0 (commit
`5d0942b`). Detalle en `doc/metodologia/decisiones_fase6.md`, «Hechos verificados el 2026-10-22 (capturas previas al
congelamiento, E1)».

## Nota del 2026-10-26 — remesas y balanza comercial (ADR-007 D3)

`make raw-rapido` (una pasada) marcó `NUEVO_PERIODO` en remesas, balanza comercial, IPI, ISI y RIN; el calendario
anunciaba remesas y balanza comercial para el 2026-10-23. Se capturaron solo esas dos, que usa el pipeline, una vez
cada una: `BCR.REMESAS_FAMILIARES_MENSUAL.v2026-10` y `BCR.BALANZA_COMERCIAL.v2026-10`, hasta 2026-M09 (M08 → M09, sin
vintages intermedios perdidos). IPI, ISI y RIN quedan para la ventana de noviembre. `verificar_l0_fisico` 85/85.
Detalle en `doc/metodologia/decisiones_fase6.md`, «Hechos verificados el 2026-10-26».

## Nota del 2026-11-02 — ventana mensual de noviembre (ADR-007 D3)

`verificar_l0_rapido.R` (una pasada) marcó 9 `NUEVO_PERIODO`. Se capturaron 7, una vez cada una, con `v2026-10`: IVAE
y IPM (hasta M08), IPI (M08), ITCER, ISI, RIN y SPNF (hasta M09). ITCER salta de M07 a M09: no hay vintage de M08.
Gobierno Central Consolidado y Panorama de las sociedades de depósito dieron timeout visible (también en un reintento) y
quedan para la ventana de diciembre. `verificar_l0_fisico` 92/92. Detalle en `doc/metodologia/decisiones_fase6.md`,
«Hechos verificados el 2026-11-02».

## Nota del 2026-11-21 — captura posterior a la publicación (ADR-007 D3), primer uso de `planear_d3()`

Primer uso del mecanismo de F7-13 (`doc/metodologia/decisiones_fase7.md`) en la copia principal de Harold.
`planear_d3()` (una pasada de `make raw-rapido`) marcó 8 `NUEVO_PERIODO`, y las 8 cumplían las condiciones de D3:

- `BCR.IPI.VIGENTE`: capturada como `BCR.IPI.VIGENTE.v2026-11` (2026-M08 → 2026-M09; sin vintages intermedios perdidos).
- `BCR.ISI`: capturada como `BCR.ISI.v2026-11` (2026-M09 → 2026-M10; sin vintages intermedios perdidos).
- `BCR.PANORAMA_BANCO_CENTRAL`: capturada como `BCR.PANORAMA_BANCO_CENTRAL.v2026-11` (2026-M09 → 2026-M10; sin
  vintages intermedios perdidos).
- `BCR.RESERVAS_INTERNACIONALES_NETAS`: capturada como `BCR.RESERVAS_INTERNACIONALES_NETAS.v2026-11` (2026-M09 →
  2026-M10; sin vintages intermedios perdidos).
- `ONEC.IPC.BASE_2009`: capturada como `ONEC.IPC.BASE_2009.v2026-11` (2026-M09 → 2026-M10; sin vintages intermedios
  perdidos). Alimenta las remesas reales de L3.
- `BCR.GOBIERNO_CENTRAL_CONSOLIDADO`, `BCR.IPP` y `BCR.PANORAMA_SOCIEDADES_DEPOSITO`: la captura falló, las tres con el
  mismo timeout (`doc/bitacora_fuentes_fragiles.md`, entrada del 2026-11-21). Quedan para la ventana de diciembre.

**Regla 9.** Ese día hubo dos pasadas de `raw-rapido` en la copia principal: la de `captura_d3()` (versión con
pregunta s/n, en la que falló el Gobierno Central y la consola dejó de aceptar respuestas) y la de `planear_d3()`, que la
reemplazó (PR #112). La segunda volvió a intentar el Gobierno Central. Queda registrado como excepción del día en que se
cambió el mecanismo: desde `planear_d3()`, `capturar_d3()` rechaza el reintento de una captura que falló con el mismo
plan.

**Almacén y verificación.** Los cinco crudos están en el almacén privado de L0 en el commit `ca5a9d6`, subido a GitHub
el 2026-11-22 con `make sincronizar-l0` (F7-14), después de que una primera sincronización dejara el commit sin push
(PR #114). `verificar_l0_fisico` 97/97. Manifiesto y `08_vintages.csv` pasan de 92 a 97 filas; las 92 anteriores no
cambian.

## Nota del 2026-12-01 — capturas para el nowcast de 2026 (ADR-007 D3, vía manual)

Una pasada de `make raw-rapido` (regla 9) marcó 8 `NUEVO_PERIODO`: `BCR.BALANZA_COMERCIAL`,
`BCR.INDICES_PRECIOS_COMERCIO_EXTERIOR`, `BCR.IPP`, `BCR.ITCER`, `BCR.IVAE.VIGENTE`,
`BCR.PANORAMA_SOCIEDADES_DEPOSITO`, `BCR.REMESAS_FAMILIARES_MENSUAL` y `BCR.SPNF_VIGENTE`. Gobierno Central
Consolidado volvió a dar error al sondear (timeout, como el 2026-11-21). No se corrió `make raw` completo ni
`planear_d3()` (habría sido una segunda pasada ese día).

Se capturaron solo las tres que alimentan el nowcast (`ejercicios/nowcast_pib_2026/`), llamando a `descargar_*()`
con `fecha_publicacion = 2026-11-01`. Las condiciones de D3 se comprobaron a mano: (a) `NUEVO_PERIODO` en la pasada de
hoy; (b) el calendario las anuncia antes de hoy (IVAE el 30 de noviembre; remesas y balanza comercial el 24); (c) es el
primer vintage de ese período.

- `BCR.IVAE.VIGENTE`: capturada como `BCR.IVAE.VIGENTE.v2026-11` (2026-M08 → 2026-M09; sin vintages intermedios
  perdidos). El BCR revisó 18 meses ya publicados, con diferencias de hasta 0.3 puntos de índice.
- `BCR.REMESAS_FAMILIARES_MENSUAL`: capturada como `BCR.REMESAS_FAMILIARES_MENSUAL.v2026-11` (2026-M09 → 2026-M10; sin
  vintages intermedios perdidos).
- `BCR.BALANZA_COMERCIAL`: capturada como `BCR.BALANZA_COMERCIAL.v2026-11` (2026-M09 → 2026-M10; sin vintages
  intermedios perdidos).

Quedan sin capturar y pasan a la ventana de diciembre (1 a 3): `BCR.INDICES_PRECIOS_COMERCIO_EXTERIOR`, `BCR.IPP`,
`BCR.ITCER`, `BCR.PANORAMA_SOCIEDADES_DEPOSITO`, `BCR.SPNF_VIGENTE` y `BCR.GOBIERNO_CENTRAL_CONSOLIDADO`. La ventana de
diciembre **no está cumplida**: falta su pasada de `make raw`.

**Almacén y verificación.** Los tres crudos están en el almacén privado de L0 (commit `8bcfd86`), subidos con
`make sincronizar-l0` (F7-14). `verificar_l0_fisico` 100/100. Manifiesto y `08_vintages.csv` pasan de 97 a 100 filas;
las 97 anteriores no cambian.
