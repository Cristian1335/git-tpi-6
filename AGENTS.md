# Guía para el asistente de IA

TPI de Sistemas de Información Geográfica. El usuario trabaja en español.
Qué hay que hacer: [ROADMAP.md](ROADMAP.md). Consigna: `practico.pdf`. Instalación: [README.md](README.md).

## Reglas
1. **No digas "funciona" sin haberlo ejecutado.** Pegá el comando y su salida, o una captura.
   Lo que no pudiste probar, decilo.
2. Una tarea del roadmap por vez: implementar, probar, mostrar evidencia, commit, push.
   Si `main` cambió, integrá antes de subir. Nunca `push --force`.
3. Pedí permiso antes de instalar programas y antes de borrar datos, volúmenes o imágenes.
   `docker compose down -v` borra la base, incluidas las observaciones cargadas.
   No ejecutes `docker builder prune` ni limpiezas generales de Docker: afectan otros proyectos.
4. No subas `datos/` ni `sig_ign.zip` a git. Repo privado: no cambies su visibilidad ni invites gente.
5. No agregues librerías sin preguntar. Respetá el estilo y las variables de `app/style.css`.
6. No cambies un valor esperado de `verificar.sh` para que pase. Si un número cambia, investigá por qué.
7. Si fallás tres veces sin avanzar, frená y explicá qué bloquea.
8. El usuario tiene que exponer el punto a): después de cada tarea explicale en pocas líneas qué
   hace, qué protocolo usa y en qué archivo está.

## Mapa del código
| Archivo | Qué hace | Para aplicar un cambio |
|---|---|---|
| `docker/compose.yml` | PostGIS, GeoServer, nginx y QGIS | `docker compose up -d` en `docker/` |
| `preparar_base.sql` | Extensión y tabla `ign.observaciones` | volver a ejecutar `levantar_todo.sh` |
| `cargar_capas.sh` | Carga los shapefiles con `ogr2ogr` | ídem |
| `analisis_b.sql` | Traza, áreas de influencia y puentes | ídem |
| `geoserver/publicar.sh` | Configura GeoServer por su API REST | `sh geoserver/publicar.sh` |
| `geoserver/styles/` | Estilos SLD | ídem; confirmá que el cambio se aplicó |
| `app/` | Visor (OpenLayers, sin compilación) | recargar el navegador sin caché |

`window.__tpi` expone `map`, `view` y `capas`, útil para probar desde el navegador.
Repetir la publicación sobre un GeoServer ya configurado puede mostrar errores de "ya existe".
La prueba definitiva de un cambio de configuración es una instalación desde cero.

## 1. Preparación
Seguí el README (descargar `sig_ign.zip`, descomprimir en `datos/`, `sh levantar_todo.sh`).
Antes, comprobá que estén libres los puertos 5440, 8080 y 8081.
La primera vez se descargan las imágenes de Docker.

## 2. Verificación automática
    sh verificar.sh          # con sudo si Docker lo pide

Tiene que terminar en `RESULTADO: TODO OK`. Si falla antes de que hayas cambiado algo, resolvé eso primero.
Comprueba base, números del punto b), WMS, WFS, archivos del visor y alta por WFS-T
(crea una fila de prueba y la borra). **No comprueba la interfaz.**

Probado el 29/11/2026 en Linux, desde un clon limpio y con las imágenes ya descargadas: TODO OK.
Con los contenedores levantados y sin cargar datos, falla (control negativo).
No se probó en Windows ni macOS. La descarga con `gh release download` tampoco se probó.

## 3. Verificación de la interfaz
Hacela en un navegador real, con tu herramienta de navegador. Si no tenés ninguna, pedile al
usuario que haga estos pasos y no marques nada como probado sin su respuesta.
Abrí http://127.0.0.1:8081 a 1366x768, con la consola del navegador abierta.

Para ir al puente del Río Negro, en la consola:

    __tpi.view.setCenter(ol.proj.fromLonLat([-59.00949,-27.42203])); __tpi.view.setZoom(13)

| Prueba | Resultado esperado |
|---|---|
| Zoom y paneo | El mapa se mueve y la escala cambia |
| Apagar y prender "Cursos de agua" | La capa desaparece y vuelve |
| Leyenda de "Red vial" | Se ve la imagen de la leyenda |
| Consulta punto sobre el puente | Aparecen al menos Puentes, Ruta Nacional 11, Red vial y Provincias |
| Resaltado de esa consulta | Cae sobre el elemento. **Hoy falla: es el Paso 0** |
| Consulta rectángulo alrededor | Lista resultados por capa |
| Medir dos puntos | Muestra la distancia en m o km |
| Agregar un punto llamado `PRUEBA` | "Elemento guardado en PostGIS" y se ve en el mapa |
| Consola | Sin errores |

Borrá después tu fila de prueba, desde `docker/`:

    docker compose exec -T postgis psql -U gis -d ign -c "delete from ign.observaciones where nombre='PRUEBA'"

Repetí el alta con línea y polígono. Revisá también el tema oscuro y un ancho de 375 px.

## 4. Ciclo por cada tarea del roadmap
1. Leé el "Listo cuando" y reproducí el estado actual.
2. Implementá lo mínimo que lo cumpla.
3. **Agregá a `verificar.sh` los chequeos de la tarea** que se puedan hacer sin navegador.
   Confirmá que fallan sin tu cambio y pasan con él.
4. Corré `sh verificar.sh` completo y repetí las pruebas de interfaz afectadas.
5. Si agregaste archivos SQL o pasos de publicación, sumalos a `levantar_todo.sh`.
6. Marcá la casilla en `ROADMAP.md`, actualizá `README.md` si cambió el uso, commit y push.

## 5. Ayuda por tarea
Las pistas marcadas "comprobar" **no se probaron**: verificalas antes de apoyarte en ellas.

- **Paso 0, resaltado.** Compará el campo `crs` de la respuesta de `GetFeatureInfo` con el
  `dataProjection` que usa `app/app.js`. Prueba: el centro de la geometría resaltada, pasado a
  longitud y latitud, queda cerca del punto consultado y no hay coordenadas `NaN`.
- **Todas las capas.** La API REST de GeoServer puede listar tablas sin publicar con
  `featuretypes.json?list=available` (comprobar). `verificar.sh` debe exigir las 47 en WMS y WFS.
  Probá la leyenda y una consulta en capas de puntos, líneas y polígonos. Las capas pesadas
  empiezan apagadas.
- **Elegir capa.** Probá también una capa que esté apagada y el modo "todas las visibles".
- **Editar y borrar.** WFS-T `Update` y `Delete`, siempre con filtro por el id del elemento.
  Probá con dos filas: la otra no puede cambiar. Escapá el texto que va en el XML.
  Comprobá si un pedido anónimo puede escribir en otras capas **sin modificar datos**
  (por ejemplo, con un filtro que no coincida con ninguna fila) y contale el resultado al usuario.
- **Buscar y cercanía.** Escapá las comillas en filtros CQL. Probá nombres con y sin acento.
  `DWITHIN` de GeoServer sobre datos en grados puede no respetar los metros (comprobar);
  `ST_DWithin` con `geography` en PostGIS trabaja en metros.
- **Simulador.** Compará contra los números del roadmap. Si usás distancia en vez de intersección
  con el área, los bordes pueden dar distinto: explicá la diferencia, no ajustes el esperado.
  En vistas SQL con parámetros, validá cada uno con una expresión regular.
- **Recorrido.** Probá de punta a punta, pausa, reanudar, salir y volver a empezar.

## 6. Cierre
Cuando termines el roadmap:
1. Instalación desde cero en un clon nuevo, avisando antes si hay que borrar volúmenes.
   Todos los clones usan el mismo nombre de proyecto y los mismos puertos: no levantes dos a la vez.
2. `sh verificar.sh` con TODO OK y toda la tabla de interfaz, incluidas las mejoras.
3. Informá: qué cambió (archivo y línea), salidas reales, qué no pudiste probar y qué queda.
