# TPI SIG — parte b): Ruta Nacional 11 en Chaco

Datos: SIG IGN 250 cargado en PostGIS (esquema `ign`, 47 capas, EPSG:4326). Consultas en `analisis_b.sql`; medidas con `geography` (metros reales).

1. **Traza de la RN11 en Chaco: 172,4 km** (68 tramos, calzada simple, asfalto; tramos con `Nro_Ruta='11'` y `Administra='Nacional'`, recortados con el polígono de Chaco).
   - Excluí 31,4 km de un camino provincial de tierra rotulado "11".
2. **Población** (suma de `CantHab` de localidades, franjas excluyentes):

   | Franja | Solo Chaco | Incluyendo otras provincias |
   |---|---|---|
   | 0–10 km | 360.983 hab. (21 localidades) | 367.669 (26) |
   | 10–20 km | 26.080 hab. (15 localidades) | 342.862 (22) |

   - La franja 10–20 km "con otras provincias" incluye la ciudad de **Corrientes** (316.782 hab.), que está en otra provincia. Decidir con el grupo cuál reportar; para una obra en Chaco, la columna "Solo Chaco" es la defendible.
   - Varias localidades de Santa Fe y Formosa tienen `CantHab = 0` (sin dato en la capa).
3. **Puentes: 21** sobre la traza (`puentes_r11.csv`, `analisis.r11_puentes`).
   - Criterio: puente a ≤ 500 m de la traza cuya ruta más cercana es la RN11. Se excluyeron 3 puentes de caminos vecinales cercanos.
   - La capa no trae nombre de puente; se identifican por el curso de agua y la localidad más cercanos (ej.: Río Bermejo en Puerto Eva Perón, Río Negro en Resistencia, Río Salado, Río Tragadero).
   - Dudoso: el puente a 286 m (Arroyo Palmira, cerca de Playa Ford). Verificar en el mapa.
