"""Figuras del informe (corredor de la RN 11, por pasos). Reutiliza el estilo de generar_mapa.py."""
import sys
src = open('/tmp/generar_mapa.py').read().split('orden = [pue')[0]
exec(src)
from qgis.core import QgsMapSettings, QgsMapRendererParallelJob
from qgis.PyQt.QtCore import QSize
OUTF = '/salida/figuras'
tr = QgsCoordinateTransform(r11.crs(), CRS, proj)
e = tr.transformBoundingBox(r11.extent()); e.grow(26000)
W = 760; H = int(W * e.height() / e.width())
def render(capas, nombre):
    ms = QgsMapSettings(); ms.setDestinationCrs(CRS); ms.setExtent(e); ms.setOutputSize(QSize(W, H)); ms.setLayers(capas)
    ms.setBackgroundColor(QColor('#f4fbff')); ms.setOutputDpi(110)
    j = QgsMapRendererParallelJob(ms); j.start(); j.waitForFinished()
    j.renderedImage().save(f'{OUTF}/{nombre}.png'); print(nombre)
base = [prov, espejos, cursos]
render([r11, vial] + base, 'fig1_traza')
render([r11, buf, vial] + base, 'fig2_buffers')
render([pue, r11, loc, buf, vial] + base, 'fig3_localidades_puentes')
app.exitQgis()
