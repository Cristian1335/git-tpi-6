# Roadmap del TPI

## Para vos, que clonás el repo
**Las tareas pendientes de este roadmap te tocan a vos.**

Si trabajás con un asistente de IA, abrilo en la carpeta del repo y pedile:
> Leé AGENTS.md y ROADMAP.md. Preparar el proyecto, verificar que todo ande y seguir el roadmap
> en orden, mostrándome la salida de cada prueba.

1. Prepará el proyecto con los pasos del [README](README.md), corré `sh verificar.sh` (ver [AGENTS.md](AGENTS.md)) y comprobá que el visor abra.
2. Hacé las tareas en el orden de este archivo, empezando por el Paso 0.
3. Probá cada una con su "Listo cuando" y recién entonces marcá la casilla.
4. Subí los cambios al repo a medida que termines cada tarea, y dejá anotado cómo funciona
   cada mejora, porque el punto a) se expone.

Entrega según la consigna: martes 01/12/2026 o jueves 03/12/2026.
El punto a) se expone; b) y c) se entregan.

## Estado al 29/11/2026
- El sistema original se levantó desde cero: 47 capas del IGN cargadas, ruta de 172,4 km,
  360.983 y 26.080 habitantes, 21 puentes.
- Funcionaron zoom, capas, leyenda, escala, consulta por punto y rectángulo (devuelven resultados),
  medición y alta de un elemento.
- PostGIS se publica en el puerto 5440.
- **Todavía no se programó ninguna mejora.**

## Paso 0: arreglar lo que falla
- [x] Consulta por punto: el resaltado de los resultados queda mal ubicado.
      Causa confirmada: `app/app.js` leía la respuesta como EPSG:4326 y
      GeoServer la devuelve en las coordenadas del mapa (EPSG:3857).
      **Listo cuando:** el resaltado cae sobre el elemento consultado.

## Mejoras del punto a)
El profesor pidió sumar funciones. Hacerlas en este orden y probar cada una antes de seguir.

- [x] **1. Todas las capas.** Publicar las 47 del IGN y agruparlas por tema, con filtro por nombre.
      **Listo cuando:** WMS y WFS GetCapabilities listan las 47 y el panel permite usarlas.
- [x] **2. Elegir capa a consultar.** Una capa o todas las visibles.
      **Listo cuando:** con una capa elegida, punto y rectángulo devuelven solo esa.
- [x] **3. Editar y borrar observaciones** (WFS-T Update y Delete).
      **Listo cuando:** los cambios de nombre y geometría se ven en la base; borrar pide
      confirmación y quita solo ese elemento.
      **Revisar:** si un usuario anónimo puede modificar otras capas (verificado: `*.*.w` restringido a `GROUP_ADMIN,ADMIN`; `tpi:provincias` responde `is read-only`).
- [x] **4. Buscar localidad y consultar cercanía.**
      **Listo cuando:** "resistencia" encuentra y centra la localidad; la distancia usa metros reales.
- [x] **5. Simulador de obra.** Elegir un tramo de la RN11 y un radio de 1 a 50 km; mostrar área,
      localidades, población y puentes.
      **Listo cuando:** tramo completo con 10 km da 360.983 hab. de Chaco; con 20 km, 387.063;
      hay 21 puentes; un tramo parcial no supera al completo.
- [x] **6. Recorrido de la RN11.** Marcador que recorre la ruta, muestra el km y avisa puentes
      y localidades.
      **Listo cuando:** llega a unos 172,4 km, avisa los 21 puentes y se puede pausar y salir.

**Para la interfaz:** mantener el estilo actual, tema claro y oscuro, que se use bien a 1366x768
y no se rompa a 375 px. Sin librerías nuevas.

Idea técnica para 5 y 6, sin probar: calcular en PostGIS y publicar las consultas como vistas SQL
con parámetros en GeoServer. La ruta ya se une en una sola línea, de sur a norte.

## Antes de entregar (informe y mapa)
- [x] Consultar si "servir las capas mencionadas" significa las 47 (la mejora 1 lo cubriría).
- [x] Agregar al informe capturas de los pasos y consultas de b).
- [x] Listar los 21 puentes uno por uno en el informe.
- [x] Verificar en el mapa los nombres de los puentes y el dudoso de Arroyo Palmira.
- [x] Confirmar con el grupo la población que se informa (solo Chaco o con otras provincias) — confirmado: solo Chaco (360.983 y 26.080 hab.).
- [x] Completar la sección 5 del informe (reproducción) y actualizar el puerto.
- [x] Agregar integrantes y número de grupo (Grupo 6: Suearez Zeniquel, Scacciaferro Wyss, Figueroa).
- [x] Mapa: sumar los nombres de las localidades abarcadas o una lista.

## Exposición
- [ ] Presentación simple: portada, cómo funciona, cómo se comunican, qué permite el visor y demo.
      Sumar las mejoras que estén terminadas y probadas.
- [ ] Aclarar que el mapa base necesita internet.
- [ ] Ensayar la demo completa y tener capturas de respaldo.
