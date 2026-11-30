#!/bin/sh
# Carga todos los shapefiles del IGN 250 a PostGIS (esquema ign). Corre dentro del contenedor qgis.
set -e
export PGCLIENTENCODING=UTF8
CONN="PG:host=postgis dbname=ign user=gis password=gis"
for f in /shp/*.shp; do
  base=$(basename "$f" .shp)
  nombre=$(printf '%s' "$base" | iconv -f UTF-8 -t ASCII//TRANSLIT | tr 'A-Z' 'a-z' | tr -cd 'a-z0-9_')
  echo "== $base -> $nombre"
  ogr2ogr -f PostgreSQL "$CONN" "$f" -nln "ign.$nombre" -lco SCHEMA=ign -lco GEOMETRY_NAME=geom \
    -lco FID=gid -lco LAUNDER=YES -lco PRECISION=NO -nlt PROMOTE_TO_MULTI -overwrite -progress -oo ENCODING=LATIN1 2>&1 | tail -1
done
