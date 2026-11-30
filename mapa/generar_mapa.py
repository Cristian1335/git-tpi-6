"""Mapa A4 (PDF) de la Ruta Nacional 11 en Chaco. Corre dentro del contenedor qgis (PyQGIS, sin interfaz)."""
import sys
from qgis.core import (QgsApplication, QgsProject, QgsVectorLayer, QgsDataSourceUri, QgsCoordinateReferenceSystem,
    QgsFillSymbol, QgsLineSymbol, QgsMarkerSymbol, QgsRuleBasedRenderer, QgsSingleSymbolRenderer, QgsSymbol,
    QgsPalLayerSettings, QgsTextFormat, QgsTextBufferSettings, QgsVectorLayerSimpleLabeling, QgsRuleBasedLabeling,
    QgsPrintLayout, QgsLayoutItemMap, QgsLayoutItemLabel, QgsLayoutItemLegend, QgsLayoutItemScaleBar,
    QgsLayoutItemPicture, QgsLayoutItemShape, QgsLayoutPoint, QgsLayoutSize, QgsLayoutExporter, QgsLayoutItemMapGrid,
    QgsLayoutItemMapOverview, QgsRectangle, QgsReferencedRectangle, QgsLayerTree, QgsLegendStyle, QgsUnitTypes,
    QgsLayoutMeasurement, QgsProperty, QgsCoordinateTransform, QgsLineSymbolLayer, QgsSimpleLineSymbolLayer, QgsFeatureRequest, Qgis)
from qgis.PyQt.QtCore import Qt, QRectF
from qgis.PyQt.QtGui import QColor, QFont

OUT = sys.argv[1] if len(sys.argv) > 1 else '/salida'
QgsApplication.setPrefixPath('/usr', True)
app = QgsApplication([], False)
app.initQgis()
proj = QgsProject.instance()
CRS = QgsCoordinateReferenceSystem('EPSG:5347')   # POSGAR 2007 / Argentina 5
proj.setCrs(CRS)

def pg(schema, tabla, nombre, key='gid'):
    u = QgsDataSourceUri()
    u.setConnection('postgis', '5432', 'ign', 'gis', 'gis')
    u.setDataSource(schema, tabla, 'geom', '', key)
    l = QgsVectorLayer(u.uri(False), nombre, 'postgres')
    assert l.isValid(), tabla
    proj.addMapLayer(l)
    return l

def col(h, a=255):
    c = QColor(h); c.setAlpha(a); return c

def fill(c, borde='#00000000', w=0.1, a=255, estilo='solid'):
    return QgsFillSymbol.createSimple({'color': col(c, a).name(QColor.NameFormat.HexArgb), 'outline_color': col(borde).name(QColor.NameFormat.HexArgb) if borde != '#00000000' else '0,0,0,0', 'outline_width': str(w), 'outline_style': estilo})

def linea(c, w, extra=None):
    d = {'line_color': c, 'line_width': str(w), 'capstyle': 'round', 'joinstyle': 'round'}
    d.update(extra or {})
    return QgsLineSymbol.createSimple(d)

def regla(raiz, etiqueta, expr, simbolo, mn=0, mx=0):
    r = QgsRuleBasedRenderer.Rule(simbolo, mn, mx, expr, etiqueta)
    raiz.appendChild(r)

def texto(tam, color='#222222', negrita=False, halo=1.0, cursiva=False):
    f = QgsTextFormat()
    fn = QFont('DejaVu Sans', 1); fn.setBold(negrita); fn.setItalic(cursiva)
    f.setFont(fn); f.setSize(tam); f.setColor(QColor(color))
    if halo:
        b = QgsTextBufferSettings(); b.setEnabled(True); b.setSize(halo); b.setColor(QColor('white')); f.setBuffer(b)
    return f

# ---------------- capas ----------------
prov = pg('ign', 'provincias', 'Provincias')
espejos = pg('ign', 'espejo_de_agua_hid', 'Espejos de agua')
cursos = pg('ign', 'curso_de_agua_hid', 'Cursos de agua')
vial = pg('ign', 'red_vial', 'Red vial')
loc = pg('analisis', 'loc_mapa', 'Localidades')
buf = pg('analisis', 'r11_buffers', 'Areas de influencia', key='')
r11 = pg('analisis', 'r11_chaco', 'RN 11', key='')
pue = pg('analisis', 'r11_puentes', 'Puentes RN 11', key='gid')

# provincias
rr = QgsRuleBasedRenderer(QgsSymbol.defaultSymbol(prov.geometryType()))
raiz = rr.rootRule(); raiz.removeChildAt(0) if raiz.children() else None
regla(raiz, 'Provincia del Chaco', '"provincia" = \'Chaco\'', fill('#fdf8e8', '#5a5a5a', 0.5))
regla(raiz, 'Provincias limítrofes', '"provincia" <> \'Chaco\'', fill('#e9e9e9', '#8a8a8a', 0.25))
prov.setRenderer(rr)
ps = QgsPalLayerSettings(); ps.fieldName = 'upper("provincia")'; ps.isExpression = True
f = texto(9, '#777777', False, 0.8); f.setSize(9); ps.setFormat(f)
ps.placement = QgsPalLayerSettings.Placement.OverPoint
ps.dist = 0
ps.fieldName = 'if("provincia"=\'Chaco\', \'\', upper("provincia"))'
pl = QgsRuleBasedLabeling(QgsRuleBasedLabeling.Rule(None))
pl.rootRule().appendChild(QgsRuleBasedLabeling.Rule(ps, 0, 0, '"provincia" <> \'Chaco\''))
pc = QgsPalLayerSettings(); pc.fieldName = "'C H A C O'"; pc.isExpression = True
fc = texto(20, '#c9b98a', True, 0); pc.setFormat(fc)
pc.placement = QgsPalLayerSettings.Placement.OverPoint
pl.rootRule().appendChild(QgsRuleBasedLabeling.Rule(pc, 0, 0, '"provincia" = \'Chaco\''))
prov.setLabeling(pl); prov.setLabelsEnabled(True)
prov_sin_rotulos = prov.clone(); prov_sin_rotulos.setLabelsEnabled(False); prov_sin_rotulos.setName('Provincias (ubicación)'); proj.addMapLayer(prov_sin_rotulos)

# espejos de agua
espejos.setRenderer(QgsSingleSymbolRenderer(fill('#b9d9f0', '#7fb2dc', 0.1)))
# cursos de agua
rr = QgsRuleBasedRenderer(QgsSymbol.defaultSymbol(cursos.geometryType())); raiz = rr.rootRule(); raiz.removeChildAt(0)
regla(raiz, 'Río principal', '"nombre" IN (\'Río Bermejo\',\'Río Paraná\',\'Río Paraguay\',\'Río Salado\',\'Río Negro\',\'Río Teuco\',\'Río Tragadero\',\'Río de Oro\',\'Río Guaycurú\')', linea('#3b86c6', 0.45))
regla(raiz, 'Curso permanente', '"tipo" = \'Corriente de Agua Perenne\'', linea('#7fb2dc', 0.12))
cursos.setRenderer(rr)
cs = QgsPalLayerSettings(); cs.fieldName = '"nombre"'; cs.isExpression = True
cs.placement = QgsPalLayerSettings.Placement.Line
cs.setFormat(texto(6.5, '#2a6fa8', False, 0.7, True))
cl = QgsRuleBasedLabeling(QgsRuleBasedLabeling.Rule(None))
cl.rootRule().appendChild(QgsRuleBasedLabeling.Rule(cs, 0, 0, '"nombre" IN (\'Río Bermejo\',\'Río Paraná\',\'Río Paraguay\',\'Río Salado\',\'Río Negro\',\'Río Teuco\')'))
cursos.setLabeling(cl); cursos.setLabelsEnabled(True)
# red vial
rr = QgsRuleBasedRenderer(QgsSymbol.defaultSymbol(vial.geometryType())); raiz = rr.rootRule(); raiz.removeChildAt(0)
regla(raiz, 'Ruta nacional', '"administra" = \'Nacional\'', linea('#e0675a', 0.35))
regla(raiz, 'Ruta provincial', '"administra" = \'Provincial\'', linea('#efa35f', 0.2))
vial.setRenderer(rr)
# áreas de influencia
rr = QgsRuleBasedRenderer(QgsSymbol.defaultSymbol(buf.geometryType())); raiz = rr.rootRule(); raiz.removeChildAt(0)
regla(raiz, 'Hasta 10 km', '"franja" = \'0-10 km\'', fill('#e8505b', '#d6303c', 0.25, 90))
regla(raiz, 'De 10 a 20 km', '"franja" = \'10-20 km\'', fill('#f7a24b', '#e8891f', 0.25, 80))
buf.setRenderer(rr)
# traza RN11 con contorno blanco
s = QgsLineSymbol.createSimple({'line_color': '#ffffff', 'line_width': '1.5', 'capstyle': 'round'})
s.appendSymbolLayer(QgsSimpleLineSymbolLayer(QColor('#7b0d0d'), 0.9))
r11.setRenderer(QgsSingleSymbolRenderer(s))
# puentes
pm = QgsMarkerSymbol.createSimple({'name': 'square', 'color': '#6a1b9a', 'outline_color': '#ffffff', 'outline_width': '0.25', 'size': '1.9'})
pue.setRenderer(QgsSingleSymbolRenderer(pm))
# localidades: afectadas (hasta 20 km) y ciudades de contexto
afect = '"franja" IS NOT NULL'
rr = QgsRuleBasedRenderer(QgsSymbol.defaultSymbol(loc.geometryType())); raiz = rr.rootRule(); raiz.removeChildAt(0)
def pt(c, sz): return QgsMarkerSymbol.createSimple({'name': 'circle', 'color': c, 'outline_color': '#ffffff', 'outline_width': '0.25', 'size': str(sz)})
regla(raiz, 'Localidad hasta 20 km de la RN 11', afect, pt('#1b2a49', 1.5))
regla(raiz, 'Otra ciudad (>100.000 hab.)', 'NOT ' + afect + ' AND "canthab" > 100000', pt('#6b6b6b', 1.8))
loc.setRenderer(rr)
l1 = QgsPalLayerSettings(); l1.fieldName = '"nombre"'; l1.isExpression = True; l1.setFormat(texto(7.5, '#111111', True, 0.9))
l1.placement = QgsPalLayerSettings.Placement.OverPoint; l1.dist = 1.2
l1.quadOffset = QgsPalLayerSettings.QuadrantPosition.QuadrantRight
l1.priority = 10
l1.dataDefinedProperties().setProperty(QgsPalLayerSettings.Property.OffsetQuad, QgsProperty.fromExpression("CASE WHEN \"nombre\" IN ('Puerto Tirol','La Leonesa') THEN 3 WHEN \"nombre\"='Resistencia' THEN 6 WHEN \"nombre\"='Barranqueras' THEN 8 ELSE 5 END"))
l1.placementSettings().setOverlapHandling(Qgis.LabelOverlapHandling.AllowOverlapIfRequired)
l2 = QgsPalLayerSettings(); l2.fieldName = '"nombre"'; l2.isExpression = True; l2.setFormat(texto(7.5, '#555555', False, 0.9))
l2.placement = QgsPalLayerSettings.Placement.OverPoint; l2.dist = 1.2
l2.quadOffset = QgsPalLayerSettings.QuadrantPosition.QuadrantRight
ll = QgsRuleBasedLabeling(QgsRuleBasedLabeling.Rule(None))
ll.rootRule().appendChild(QgsRuleBasedLabeling.Rule(l1, 0, 0, afect + ' AND "canthab" >= 500 AND "provincia" = \'Chaco\''))
ll.rootRule().appendChild(QgsRuleBasedLabeling.Rule(l2, 0, 0, 'NOT ' + afect + ' AND "canthab" > 100000'))
loc.setLabeling(ll); loc.setLabelsEnabled(True)

orden = [pue, r11, loc, vial, buf, cursos, espejos, prov]   # de arriba hacia abajo
raiz_arbol = proj.layerTreeRoot()
raiz_arbol.setHasCustomLayerOrder(True)
raiz_arbol.setCustomLayerOrder(orden)

# ---------------- extensión ----------------
chaco = next(prov.getFeatures(QgsFeatureRequest().setFilterExpression('"provincia"=\'Chaco\'')))
tr = QgsCoordinateTransform(prov.crs(), CRS, proj)
ext = tr.transformBoundingBox(chaco.geometry().boundingBox())

# ---------------- composición A4 ----------------
lay = QgsPrintLayout(proj); lay.initializeDefaults()
from qgis.core import QgsLayoutItemPage
lay.pageCollection().page(0).setPageSize('A4', QgsLayoutItemPage.Orientation.Portrait)
mm = Qgis.LayoutUnit.Millimeters
def pos(x, y): return QgsLayoutPoint(x, y, mm)
def tam(w, h): return QgsLayoutSize(w, h, mm)

def etiqueta(txt, x, y, w, h, pt_=9, neg=False, color='#1a1a1a', al=Qt.AlignmentFlag.AlignLeft, va=Qt.AlignmentFlag.AlignTop, html=False, cursiva=False):
    e = QgsLayoutItemLabel(lay); e.setText(txt); 
    e.setTextFormat(texto(pt_, color, neg, 0, cursiva))
    e.setHAlign(al); e.setVAlign(va); e.attemptMove(pos(x, y)); e.attemptResize(tam(w, h)); lay.addLayoutItem(e); return e

# título
etiqueta('Ruta Nacional 11 en la provincia del Chaco', 8, 7, 194, 10, 21, True, '#7b0d0d')
etiqueta('Traza, áreas de influencia de 10 y 20 km, localidades abarcadas y puentes', 8, 18, 194, 6, 10.5, False, '#444444')
fr = QgsLayoutItemShape(lay); fr.setShapeType(QgsLayoutItemShape.Shape.Rectangle)
fr.setSymbol(QgsFillSymbol.createSimple({'color': '#7b0d0d', 'outline_style': 'no'})); fr.attemptMove(pos(8, 25)); fr.attemptResize(tam(194, 0.8)); lay.addLayoutItem(fr)

# mapa principal
MX, MY, MW, MH = 8, 28, 194, 177
m = QgsLayoutItemMap(lay); m.attemptMove(pos(MX, MY)); m.attemptResize(tam(MW, MH))
m.setCrs(CRS); m.setLayers(orden)
cx, cy = ext.center().x(), ext.center().y()
asp = MW / MH
w_ = max(ext.width(), ext.height() * asp) * 1.06; h_ = w_ / asp
m.setExtent(QgsRectangle(cx - w_ / 2, cy - h_ / 2, cx + w_ / 2, cy + h_ / 2))
m.setFrameEnabled(True); m.setFrameStrokeWidth(QgsLayoutMeasurement(0.4, mm))
m.setBackgroundColor(QColor('#f4fbff')); m.setBackgroundEnabled(True)
g = QgsLayoutItemMapGrid('Grilla', m); m.grids().addGrid(g)
g.setCrs(QgsCoordinateReferenceSystem('EPSG:4326')); g.setIntervalX(1.0); g.setIntervalY(1.0)
g.setStyle(QgsLayoutItemMapGrid.GridStyle.FrameAnnotationsOnly)
g.setFrameStyle(QgsLayoutItemMapGrid.FrameStyle.Zebra); g.setFrameWidth(1.6); g.setFramePenSize(0.2)
g.setAnnotationEnabled(True)
g.setAnnotationPrecision(0)
g.setAnnotationFormat(QgsLayoutItemMapGrid.AnnotationFormat.DecimalWithSuffix)
for lado in (QgsLayoutItemMapGrid.BorderSide.Left, QgsLayoutItemMapGrid.BorderSide.Right, QgsLayoutItemMapGrid.BorderSide.Top, QgsLayoutItemMapGrid.BorderSide.Bottom):
    g.setAnnotationPosition(QgsLayoutItemMapGrid.AnnotationPosition.OutsideMapFrame, lado)
    g.setAnnotationDirection(QgsLayoutItemMapGrid.AnnotationDirection.Horizontal if lado in (QgsLayoutItemMapGrid.BorderSide.Top, QgsLayoutItemMapGrid.BorderSide.Bottom) else QgsLayoutItemMapGrid.AnnotationDirection.Vertical, lado)
g.setAnnotationFont(QFont('DejaVu Sans', 6)); g.setAnnotationFrameDistance(0.8)
g.setFrameSideFlags(QgsLayoutItemMapGrid.FrameSideFlag.FrameLeft | QgsLayoutItemMapGrid.FrameSideFlag.FrameRight | QgsLayoutItemMapGrid.FrameSideFlag.FrameTop | QgsLayoutItemMapGrid.FrameSideFlag.FrameBottom)
lay.addLayoutItem(m)

# flecha norte
n = QgsLayoutItemPicture(lay); n.setPicturePath(':/images/north_arrows/layout_default_north_arrow.svg')
n.attemptMove(pos(MX + MW - 16, MY + 5)); n.attemptResize(tam(10, 12)); n.setBackgroundEnabled(True); n.setBackgroundColor(QColor(255, 255, 255, 200)); lay.addLayoutItem(n)
# barra de escala
sb = QgsLayoutItemScaleBar(lay); sb.setLinkedMap(m); sb.setUnits(QgsUnitTypes.DistanceUnit.DistanceKilometers)
sb.setNumberOfSegments(2); sb.setNumberOfSegmentsLeft(0); sb.setUnitsPerSegment(50); sb.setUnitLabel('km'); sb.setStyle('Single Box')
sb.setTextFormat(texto(7, '#222222', False, 0)); sb.setHeight(2.2); sb.setBackgroundEnabled(True); sb.setBackgroundColor(QColor(255, 255, 255, 220)); sb.attemptMove(pos(MX + 3, MY + MH - 16)); lay.addLayoutItem(sb)
# escala numérica
esc = etiqueta('', MX + 3, MY + MH - 22, 60, 5, 7.5, True, '#222222')

# ---------------- leyenda ----------------
lg = QgsLayoutItemLegend(lay); lg.setLinkedMap(m); lg.setAutoUpdateModel(False)
mod = lg.model(); rt = mod.rootGroup(); rt.clear()
for lyr, nombre in ((r11, 'RN 11 (traza en Chaco)'), (pue, 'Puente sobre la traza (21)'), (loc, 'Localidades'),
                    (buf, 'Áreas de influencia'), (vial, 'Red vial'), (cursos, 'Hidrografía'), (espejos, 'Lagunas y bañados'), (prov, 'Límites')):
    nodo = rt.addLayer(lyr); nodo.setName(nombre)
lg.setColumnCount(2); lg.setSplitLayer(False); lg.setEqualColumnWidth(True); lg.setTitle('Referencias'); lg.setSymbolHeight(2.6); lg.setSymbolWidth(7); lg.setBoxSpace(1.5)
lg.setStyleFont(QgsLegendStyle.Style.Title, QFont('DejaVu Sans', 9, QFont.Weight.Bold))
lg.setStyleFont(QgsLegendStyle.Style.Subgroup, QFont('DejaVu Sans', 7, QFont.Weight.Bold))
lg.setStyleFont(QgsLegendStyle.Style.SymbolLabel, QFont('DejaVu Sans', 7))
lg.attemptMove(pos(8, 209)); lg.setFrameEnabled(True); lg.setFrameStrokeWidth(QgsLayoutMeasurement(0.2, mm)); lay.addLayoutItem(lg)

# ---------------- mapa de ubicación ----------------
ub = QgsLayoutItemMap(lay); ub.attemptMove(pos(104, 209)); ub.attemptResize(tam(32, 64)); ub.setCrs(CRS); ub.setLayers([prov_sin_rotulos])
# fijo a Argentina continental
arg = tr.transformBoundingBox(QgsRectangle(-74, -56, -53, -21))
ub.setExtent(arg)
ub.setBackgroundColor(QColor('#f4fbff')); ub.setFrameEnabled(True)
ov = QgsLayoutItemMapOverview('Chaco', ub); ub.overviews().addOverview(ov); ov.setLinkedMap(m)
ov.setFrameSymbol(QgsFillSymbol.createSimple({'color': '255,0,0,80', 'outline_color': '#b00000', 'outline_width': '0.5'}))
lay.addLayoutItem(ub)
etiqueta('Ubicación en Argentina', 104, 274, 32, 4, 6.2, True, '#444444', Qt.AlignmentFlag.AlignHCenter)

# ---------------- datos clave ----------------
cuadro = ('DATOS CLAVE\n'
 'Traza en Chaco: 172,4 km (calzada simple, asfalto).\n'
 'Población 0–10 km: 360.983 hab. (21 localidades).\n'
 'Población 10–20 km: 26.080 hab. (15 localidades).\n'
 'Puentes sobre la traza: 21.\n\n'
 'LOCALIDADES ABARCADAS (CHACO)\n'
 'Hasta 10 km: Resistencia (274.490), Barranqueras (50.738), Fontana (26.745), Margarita Belén (4.591), Basail (1.960), Colonia Benítez (1.928), Puerto Eva Perón (531), Campo Las Palmas del Chaco Austral, Col. Cabral Cué, Col. Fiorencia, Col. Palmira, El Retiro, Lapacho, Loma Alta, Los Palmares, Playa Ford, Rincón de Luna, Tacuari y 3 s/n.\n'
 'De 10 a 20 km: La Leonesa (8.420), Puerto Tirol (7.855), Las Palmas (5.434), General Vedia (1.840), Puerto Bermejo Nuevo (1.503), Selvas del Río de Oro (502), Col. Báranda (391), Col. Popular (135), Campo Bravo, Campo J. Billerio, Campo Varela, Col. Cancha Larga, Col. El Fiscal, Col. Las Mercedes y La Pelegrina.')
etiqueta(cuadro, 142, 209, 60, 75, 5.7, False, '#1a1a1a')
pie = ('Fuente: IGN, SIG 250 (2011); población según el campo CantHab de la capa Localidades. Sólo localidades de Chaco; la ciudad de Corrientes '
       '(316.782 hab.) cae en la franja de 10 a 20 km pero pertenece a otra provincia. Elaboración propia (Grupo 6) con PostGIS y QGIS. '
       'Proyección: POSGAR 2007 / Argentina faja 5 (EPSG:5347). Grilla en grados (WGS84). Sistemas de Información Geográfica – UTN FRRe – 2026.')
etiqueta(pie, 8, 286, 194, 8, 5.8, False, '#555555')

def actualizar_escala():
    esc.setText('Escala 1:{:,.0f} (A4)'.format(m.scale()).replace(',', '.'))
actualizar_escala()
lay.refresh()

ex = QgsLayoutExporter(lay)
st = QgsLayoutExporter.PdfExportSettings(); st.dpi = 300
r = ex.exportToPdf(OUT + '/mapa_r11_chaco_A4.pdf', st)
print('PDF', r)
si = QgsLayoutExporter.ImageExportSettings(); si.dpi = 110
print('PNG', ex.exportToImage(OUT + '/mapa_r11_chaco_A4_prev.png', si))
app.exitQgis()
