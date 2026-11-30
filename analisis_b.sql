-- TPI SIG · parte b): Ruta Nacional 11 en la provincia del Chaco
create schema if not exists analisis;
drop table if exists analisis.r11_chaco cascade;
create table analisis.r11_chaco as
select st_multi(st_intersection(st_union(r.geom), ch.geom))::geometry(MultiLineString,4326) geom
from ign.red_vial r, (select geom from ign.provincias where provincia='Chaco') ch
where r.nro_ruta='11' and r.administra='Nacional' and st_intersects(r.geom,ch.geom)
group by ch.geom;
create index on analisis.r11_chaco using gist(geom);

-- línea única ordenada de sur a norte (para simulador de tramos y recorrido)
drop table if exists analisis.r11_linea;
create table analisis.r11_linea as
with m as (select st_linemerge(geom) g from analisis.r11_chaco)
select 1 as id,
  (case when st_y(st_startpoint(g)) > st_y(st_endpoint(g)) then st_reverse(g) else g end)::geometry(LineString,4326) as geom,
  round((st_length(g::geography)/1000)::numeric, 3) as total_km
from m;
create index on analisis.r11_linea using gist(geom);

-- buffers excluyentes (geography -> metros reales)
drop table if exists analisis.r11_buffers;
create table analisis.r11_buffers as
with b10 as (select st_buffer(geom::geography,10000)::geometry g from analisis.r11_chaco),
     b20 as (select st_buffer(geom::geography,20000)::geometry g from analisis.r11_chaco)
select '0-10 km'::text franja, g geom from b10
union all select '10-20 km', st_difference(b20.g,b10.g) from b10,b20;
create index on analisis.r11_buffers using gist(geom);

-- puentes sobre la R11: dentro de 500 m de la traza y con la R11 como vía más cercana
drop table if exists analisis.r11_puentes;
create table analisis.r11_puentes as
with c as (
  select p.gid, p.geom, p.material, p.tipo,
         (select v.nro_ruta from ign.red_vial v order by p.geom <-> v.geom limit 1) ruta_cercana,
         st_distance(p.geom::geography, r.geom::geography) dist_m
  from ign.puente_red_vial_puntos p, analisis.r11_chaco r
  where st_dwithin(p.geom::geography, r.geom::geography, 500))
select c.gid, c.material, round(c.dist_m::numeric) dist_m, st_centroid(c.geom)::geometry(Point,4326) geom,
  (select l.nombre from ign.localidades l order by l.geom <-> c.geom limit 1) localidad_cercana,
  (select round((st_distance(l.geom::geography, c.geom::geography)/1000)::numeric,1) from ign.localidades l order by l.geom <-> c.geom limit 1) km_a_localidad,
  (select a.nombre from ign.curso_de_agua_hid a where a.nombre is not null and a.nombre<>'' order by a.geom <-> c.geom limit 1) curso_agua
from c where c.ruta_cercana='11';

-- localidades para el mapa: dentro de las franjas, más ciudades de contexto (>100.000 hab.)
drop table if exists analisis.loc_mapa;
create table analisis.loc_mapa as
select l.gid, l.nombre, l.canthab, l.provincia,
  (select b.franja from analisis.r11_buffers b where st_intersects(b.geom,l.geom) order by b.franja limit 1) franja,
  l.geom
from ign.localidades l
where exists (select 1 from analisis.r11_buffers b where st_intersects(b.geom,l.geom)) or l.canthab > 100000;
