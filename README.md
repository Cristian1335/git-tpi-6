# TPI SIG 2026

Entregables (en `salida/`): `mapa_r11_chaco_A4.pdf` (parte c), `INFORME_TPI_SIG.pdf` (partes a y b), `puentes_r11.csv`.
Detalle de resultados: `RESULTADOS_b.md`. Informe fuente: `INFORME.html`.

## Preparar después de clonar
Requisitos: Docker con Compose, `curl` y `sh` (en Windows, WSL 2 o Git Bash).

Los datos del IGN no están en git por su tamaño. Están en la sección **Releases** del repo (`sig_ign.zip`, 248 MB).
Descargarlo desde la web, o con GitHub CLI, y descomprimirlo en `datos/`. Desde la raíz del repo:

    gh release download datos-ign --pattern sig_ign.zip
    mkdir -p datos && unzip sig_ign.zip -d datos

## Levantar todo (desde cero)
    sh levantar_todo.sh        # requiere datos/sig_ign/SIG_IGN2011
En Linux, si Docker pide permisos: `sudo sh levantar_todo.sh`.

Visor web: http://127.0.0.1:8081 · GeoServer: http://127.0.0.1:8080/geoserver (admin / geoserver) · PostGIS: 127.0.0.1:5440 (gis / gis, base `ign`).
Son contraseñas de práctica: no usarlas en un servidor accesible desde afuera.
Si la base está vacía: `docker compose cp ../cargar_capas.sh qgis:/tmp/ && docker compose exec qgis sh /tmp/cargar_capas.sh`, después `analisis_b.sql`.

## Regenerar el mapa y las figuras
    docker compose cp ../mapa/generar_mapa.py qgis:/tmp/ && docker compose exec qgis python3 /tmp/generar_mapa.py /salida
    docker compose cp ../mapa/figuras.py qgis:/tmp/ && docker compose exec qgis python3 /tmp/figuras.py

## Verificar
    sh verificar.sh               # tiene que terminar en "RESULTADO: TODO OK"

La interfaz se prueba en el navegador: ver [AGENTS.md](AGENTS.md).

## Parar o borrar
Desde `docker/`:

    docker compose --profile tools stop       # para y conserva la base
    docker compose --profile tools down -v    # BORRA la base, incluidas las observaciones cargadas
