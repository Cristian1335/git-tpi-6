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

# Vistas SQL parametrizadas (búsqueda sin acentos y cercanía en metros reales con geography)
pub_vista() { # store nombre xml
  code=$(curl -s $A -H 'Content-Type: application/xml; charset=utf-8' -X POST "$GS/workspaces/tpi/datastores/$1/featuretypes" -d "$3" -o /dev/null -w '%{http_code}')
  if [ "$code" != "201" ]; then
    code=$(curl -s $A -H 'Content-Type: application/xml; charset=utf-8' -X PUT "$GS/workspaces/tpi/datastores/$1/featuretypes/$2" -d "$3" -o /dev/null -w '%{http_code}')
  fi
  echo "vista $2: $code"
}
pub_vista ign buscar_localidades '
<featureType>
  <name>buscar_localidades</name>
  <nativeName>buscar_localidades</nativeName>
  <title>Búsqueda de localidades</title>
  <srs>EPSG:4326</srs>
  <nativeBoundingBox><minx>-73.6</minx><maxx>-53.6</maxx><miny>-55.1</miny><maxy>-21.8</maxy><crs>EPSG:4326</crs></nativeBoundingBox>
  <latLonBoundingBox><minx>-73.6</minx><maxx>-53.6</maxx><miny>-55.1</miny><maxy>-21.8</maxy><crs>EPSG:4326</crs></latLonBoundingBox>
  <enabled>true</enabled>
  <metadata>
    <entry key="JDBC_VIRTUAL_TABLE">
      <virtualTable>
        <name>buscar_localidades</name>
        <sql>select gid, nombre, provincia, departamen, canthab, geom from ign.localidades where translate(lower(nombre), U&amp;&apos;\00e1\00e9\00ed\00f3\00fa\00fc\00f1\00c1\00c9\00cd\00d3\00da\00dc\00d1&apos;, &apos;aeiouunaeiouun&apos;) like &apos;%&apos; || translate(lower(&apos;%q%&apos;), U&amp;&apos;\00e1\00e9\00ed\00f3\00fa\00fc\00f1\00c1\00c9\00cd\00d3\00da\00dc\00d1&apos;, &apos;aeiouunaeiouun&apos;) || &apos;%&apos; order by (provincia = &apos;Chaco&apos;) desc, canthab desc nulls last, nombre limit 25</sql>
        <escapeSql>false</escapeSql>
        <keyColumn>gid</keyColumn>
        <geometry><name>geom</name><type>MultiPoint</type><srid>4326</srid></geometry>
        <parameter><name>q</name><defaultValue>Resistencia</defaultValue><regexpValidator>^[a-zA-Z0-9 áéíóúüñÁÉÍÓÚÜÑ\.\-]{1,60}$</regexpValidator></parameter>
      </virtualTable>
    </entry>
  </metadata>
</featureType>'

pub_vista ign cercania '
<featureType>
  <name>cercania</name>
  <nativeName>cercania</nativeName>
  <title>Consulta de cercanía (metros reales)</title>
  <srs>EPSG:4326</srs>
  <nativeBoundingBox><minx>-73.6</minx><maxx>-53.6</maxx><miny>-55.1</miny><maxy>-21.8</maxy><crs>EPSG:4326</crs></nativeBoundingBox>
  <latLonBoundingBox><minx>-73.6</minx><maxx>-53.6</maxx><miny>-55.1</miny><maxy>-21.8</maxy><crs>EPSG:4326</crs></latLonBoundingBox>
  <enabled>true</enabled>
  <metadata>
    <entry key="JDBC_VIRTUAL_TABLE">
      <virtualTable>
        <name>cercania</name>
        <sql>with pt as (select ST_SetSRID(ST_MakePoint(%lon%, %lat%), 4326)::geography g) select id, categoria, nombre, detalle, dist_m, geom from (select &apos;loc_&apos; || gid as id, &apos;Localidad&apos; as categoria, nombre, coalesce(provincia, &apos;&apos;) || case when canthab &gt; 0 then &apos; · &apos; || canthab || &apos; hab.&apos; else &apos;&apos; end as detalle, round(ST_Distance(l.geom::geography, pt.g)::numeric) as dist_m, ST_PointOnSurface(l.geom) as geom from ign.localidades l, pt where ST_DWithin(l.geom::geography, pt.g, %radio_m%) union all select &apos;pue_&apos; || gid as id, &apos;Puente&apos; as categoria, coalesce(nombre, tipo, &apos;Puente #&apos; || gid) as nombre, coalesce(material, &apos;&apos;) as detalle, round(ST_Distance(p.geom::geography, pt.g)::numeric) as dist_m, ST_PointOnSurface(p.geom) as geom from ign.puente_red_vial_puntos p, pt where ST_DWithin(p.geom::geography, pt.g, %radio_m%)) u order by dist_m asc limit 100</sql>
        <escapeSql>false</escapeSql>
        <keyColumn>id</keyColumn>
        <geometry><name>geom</name><type>Point</type><srid>4326</srid></geometry>
        <parameter><name>lon</name><defaultValue>-58.9867</defaultValue><regexpValidator>^-?[0-9]+(\.[0-9]+)?$</regexpValidator></parameter>
        <parameter><name>lat</name><defaultValue>-27.4514</defaultValue><regexpValidator>^-?[0-9]+(\.[0-9]+)?$</regexpValidator></parameter>
        <parameter><name>radio_m</name><defaultValue>15000</defaultValue><regexpValidator>^[0-9]{2,6}$</regexpValidator></parameter>
      </virtualTable>
    </entry>
  </metadata>
</featureType>'

# WFS transaccional (insertar features desde la app web)
curl -s $A $J -X PUT $GS/services/wfs/workspaces/tpi/settings -d '{"wfs":{"serviceLevel":"TRANSACTIONAL","enabled":true}}' -o /dev/null -w "wfs-t: %{http_code}\n"

# escritura anónima solo sobre la capa editable (entorno local de práctica)
curl -s $A $J -X POST $GS/security/acl/layers -d '{"tpi.observaciones.w":"*"}' -o /dev/null -w "acl observaciones: %{http_code}\n" || true
