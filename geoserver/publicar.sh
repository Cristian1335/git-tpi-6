#!/bin/sh
# Publica las capas del TPI en GeoServer (WMS + WFS) vía REST. Idempotente salvo errores de "ya existe".
set -u
GS=http://127.0.0.1:8080/geoserver/rest
A="-u admin:geoserver"
J='-H Content-Type:application/json'
cd "$(dirname "$0")"

curl -s $A $J -X POST $GS/workspaces -d '{"workspace":{"name":"tpi"}}' >/dev/null

ds() { # nombre schema
  curl -s $A $J -X POST $GS/workspaces/tpi/datastores -d "{\"dataStore\":{\"name\":\"$1\",\"connectionParameters\":{\"entry\":[
   {\"@key\":\"host\",\"\$\":\"postgis\"},{\"@key\":\"port\",\"\$\":\"5432\"},{\"@key\":\"database\",\"\$\":\"ign\"},
   {\"@key\":\"user\",\"\$\":\"gis\"},{\"@key\":\"passwd\",\"\$\":\"gis\"},{\"@key\":\"dbtype\",\"\$\":\"postgis\"},
   {\"@key\":\"schema\",\"\$\":\"$2\"},{\"@key\":\"Expose primary keys\",\"\$\":\"true\"},{\"@key\":\"Loose bbox\",\"\$\":\"true\"}]}}}" >/dev/null
}
ds ign ign
ds analisis analisis

for f in styles/*.sld; do
  n=$(basename "$f" .sld)
  curl -s $A $J -X POST $GS/workspaces/tpi/styles -d "{\"style\":{\"name\":\"$n\",\"filename\":\"$n.sld\"}}" >/dev/null
  curl -s $A -H 'Content-Type: application/vnd.ogc.sld+xml' -X PUT "$GS/workspaces/tpi/styles/$n" --data-binary @"$f" -o /dev/null -w "estilo $n: %{http_code}\n"
done

pub() { # store tabla titulo estilo
  curl -s $A $J -X POST "$GS/workspaces/tpi/datastores/$1/featuretypes?recalculate=nativebbox,latlonbbox" \
    -d "{\"featureType\":{\"name\":\"$2\",\"nativeName\":\"$2\",\"title\":\"$3\",\"srs\":\"EPSG:4326\",\"enabled\":true}}" -o /dev/null -w "capa $2: %{http_code}\n"
  curl -s $A $J -X PUT "$GS/layers/tpi:$2" -d "{\"layer\":{\"defaultStyle\":{\"name\":\"tpi:$4\",\"workspace\":\"tpi\"}}}" -o /dev/null
}
pub ign provincias "Provincias" tpi_provincias
pub ign red_vial "Red vial" tpi_red_vial
pub ign localidades "Localidades" tpi_localidades
pub ign puente_red_vial_puntos "Puentes" tpi_puentes
pub ign curso_de_agua_hid "Cursos de agua" tpi_cursos_agua
pub ign espejo_de_agua_hid "Espejos de agua" tpi_espejos_agua
pub analisis r11_chaco "Ruta Nacional 11 en Chaco" tpi_r11
pub analisis r11_buffers "Áreas de influencia (10 y 20 km)" tpi_buffers
pub ign observaciones "Observaciones (editable)" tpi_observaciones

# WFS transaccional (insertar features desde la app web)
curl -s $A $J -X PUT $GS/services/wfs/workspaces/tpi/settings -d '{"wfs":{"serviceLevel":"TRANSACTIONAL","enabled":true}}' -o /dev/null -w "wfs-t: %{http_code}\n"

# escritura anónima solo sobre la capa editable (entorno local de práctica)
curl -s $A $J -X POST $GS/security/acl/layers -d '{"tpi.observaciones.w":"*"}' -o /dev/null -w "acl observaciones: %{http_code}\n" || true
