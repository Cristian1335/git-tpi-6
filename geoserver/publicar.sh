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

# Resto de las 47 capas del IGN
pub ign pais_lim "País (límite nacional)" tpi_ign_poligono
pub ign ejido "Ejidos urbanos" tpi_ign_poligono
pub ign isla "Islas" tpi_ign_poligono
pub ign limite_politico_administrativo_lim "Límites político-administrativos" tpi_ign_linea
pub ign vias_secundarias "Vías secundarias" tpi_ign_linea
pub ign red_ferroviaria "Red ferroviaria" tpi_ign_linea
pub ign edificios_ferroviarios "Edificios ferroviarios" tpi_ign_edif
pub ign infraestructura_aeroportuaria_punto "Infraestructura aeroportuaria" tpi_ign_punto
pub ign estructuras_portuarias "Estructuras portuarias" tpi_ign_punto
pub ign obra_portuaria "Obras portuarias" tpi_ign_punto
pub ign salvado_de_obstaculo "Salvado de obstáculo" tpi_ign_punto
pub ign sealizaciones "Señalizaciones" tpi_ign_punto
pub ign marcas_y_seales "Marcas y señales" tpi_ign_punto
pub ign infraestructura_hidro "Infraestructura hidrográfica" tpi_ign_punto
pub ign muro_embalse "Muros de embalse" tpi_ign_linea
pub ign edificio_de_salud_ips "Edificios de salud" tpi_ign_edif
pub ign edif_educacion "Edificios de educación" tpi_ign_edif
pub ign edificio_de_seguridad_ips "Edificios de seguridad" tpi_ign_edif
pub ign edificio_publico_ips "Edificios públicos" tpi_ign_edif
pub ign edif_religiosos "Edificios religiosos" tpi_ign_edif
pub ign edif_depor_y_esparcimiento "Deporte y esparcimiento" tpi_ign_edif
pub ign edif_construcciones_turisticas "Construcciones turísticas" tpi_ign_edif
pub ign otras_edificaciones "Otras edificaciones" tpi_ign_edif
pub ign complejo_de_energia_ene "Complejos de energía" tpi_ign_punto
pub ign lneas_de_conduccin_ene "Líneas de conducción eléctrica" tpi_ign_linea
pub ign obra_de_comunicacin "Obras de comunicación" tpi_ign_punto
pub ign actividades_agropecuarias "Actividades agropecuarias" tpi_ign_punto
pub ign actividades_economicas "Actividades económicas" tpi_ign_punto
pub ign curvas_de_nivel "Curvas de nivel" tpi_ign_relieve
pub ign puntos_de_alturas_topograficas "Alturas topográficas" tpi_ign_punto
pub ign puntos_del_terreno "Puntos del terreno" tpi_ign_punto
pub ign sue_congelado "Suelo congelado" tpi_ign_poligono
pub ign sue_consolidado "Suelo consolidado" tpi_ign_poligono
pub ign sue_costero "Suelo costero" tpi_ign_poligono
pub ign sue_hidromorfologico "Suelo hidromorfológico" tpi_ign_poligono
pub ign sue_no_consolidado "Suelo no consolidado" tpi_ign_poligono
pub ign veg_arborea "Vegetación arbórea" tpi_ign_veg
pub ign veg_arbustiva "Vegetación arbustiva" tpi_ign_veg
pub ign veg_cultivos "Cultivos" tpi_ign_veg
pub ign veg_hidrofila "Vegetación hidrófila" tpi_ign_veg
pub ign veg_suelo_desnudo "Suelo desnudo" tpi_ign_veg

# WFS transaccional (insertar features desde la app web)
curl -s $A $J -X PUT $GS/services/wfs/workspaces/tpi/settings -d '{"wfs":{"serviceLevel":"TRANSACTIONAL","enabled":true}}' -o /dev/null -w "wfs-t: %{http_code}\n"

# escritura anónima solo sobre la capa editable (entorno local de práctica)
curl -s $A $J -X POST $GS/security/acl/layers -d '{"tpi.observaciones.w":"*"}' -o /dev/null -w "acl observaciones: %{http_code}\n" || true
