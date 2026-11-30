-- Esquemas y tabla editable (se corre antes de cargar las capas)
create extension if not exists postgis;
create schema if not exists ign;
create table if not exists ign.observaciones(
  gid serial primary key, nombre text, tipo text, descripcion text, fecha date default current_date,
  geom geometry(Geometry,4326));
create index if not exists observaciones_geom_gix on ign.observaciones using gist(geom);
