"""Genera tunel_piedra_geo.scad: perfil del túnel de piedra y la lista de piedras.
Uso: python3 gen/gen_tunel_piedra.py [alto_libre_mm] [ancho_libre_mm]"""
import sys, math, random, os
from shapely.geometry import Polygon, LineString, box
from shapely.ops import unary_union

R = float(os.environ.get('R', 325.0))      # radio línea central (igual que tren_arbol.scad)
ALTO = float(sys.argv[1]) if len(sys.argv) > 1 else 100.0   # altura libre desde la base del anillo
ANCHO = float(sys.argv[2]) if len(sys.argv) > 2 else 60.0   # ancho libre sobre la vía
SPAN = 36.0                     # grados (cubre una curva completa del tren)
ZB = float(os.environ.get('ZB', 10.0))  # cima de las bandas del anillo (piso+labio)
W0 = 19.5                       # medio ancho del hueco a la altura de las bandas
T = 6.0                         # espesor del muro (núcleo)
random.seed(7)

w = ANCHO / 2
zs = ALTO - w                   # arranque de la ojiva
# media ojiva (derecha), de arriba hacia abajo, pendientes <= 45° en el techo
og = [(0, ALTO), (w*0.33, ALTO - w*0.12-0.21*w), (w*0.66, ALTO - w*0.3-0.36*w), (w*0.9, zs + w*0.42), (w, zs)]
og = [(0, ALTO), (w*0.30, ALTO-w*0.30), (w*0.58, ALTO-w*0.60), (w*0.82, ALTO-w*0.86), (w, zs)]
right = og + [(w, ZB+10+(w-W0)), (W0, ZB+10), (W0, ZB-30)]
hueco = Polygon([(-x, z) for x, z in reversed(right)] + right[1:])
hueco = Polygon(right[::-1] + [(-x, z) for x, z in right[1:]])
corte = box(-200, ZB, 200, 300)
nucleo = hueco.buffer(T, join_style=2).intersection(corte)
zocalo = unary_union([box(W0-0.5, ZB, W0+11, ZB+9), box(-W0-11, ZB, -W0+0.5, ZB+9)])
cuerpo = unary_union([nucleo, zocalo]).difference(hueco)

def fmt(p): return "[" + ",".join(f"[{x:.2f},{z:.2f}]" for x, z in p) + "]"

def poly_offset_line(pts, d):
    """desplaza una polilínea (x,z) hacia afuera (izquierda al recorrer de pie izq. a pie der.)"""
    out = []
    for i, (x, z) in enumerate(pts):
        a = pts[max(i-1, 0)]; b = pts[min(i+1, len(pts)-1)]
        tx, tz = b[0]-a[0], b[1]-a[1]; L = math.hypot(tx, tz) or 1
        nx, nz = -tz/L, tx/L
        out.append((x + nx*d, z + nz*d))
    return out

def recorrido(poly_line, a, b, n=6):
    L = poly_line.length
    return [poly_line.interpolate(min(max(a + (b-a)*i/n, 0), L)).coords[0] for i in range(n+1)]

# línea exterior del núcleo, desde el pie izquierdo sobre el zócalo hasta el derecho
ext = hueco.buffer(T, join_style=2).exterior
pts = [p for p in ext.coords if p[1] >= ZB+9-0.01]
# ordenar: tomar la parte sobre el zócalo y recorrer de izquierda (x<0) a derecha pasando por arriba
pts = sorted(set(pts), key=lambda p: (0 if p[0] < 0 else 1, p[1] if p[0] < 0 else -p[1]))
linea = LineString(pts)

piedras = []      # [ángulo_inicio, ángulo, polígono]
L = linea.length
n_hiladas = max(1, round(L / 11.5))
paso_s = L / n_hiladas
largo_piedra = 21.0
for k in range(n_hiladas):
    s0, s1 = k*paso_s + 0.5, (k+1)*paso_s - 0.5
    inner = recorrido(linea, s0, s1)
    h = random.uniform(1.3, 2.3)
    outer = poly_offset_line(recorrido(linea, s0+0.9, s1-0.9), h)
    inner_in = poly_offset_line(inner, -1.5)
    poly = inner_in + outer[::-1]
    radio = R + abs(inner[0][0])
    da = math.degrees(largo_piedra / (R + 25))
    off = 0.5 if k % 2 else 0.0
    a = -SPAN/2 - off*da
    while a < SPAN/2:
        a0 = max(a, -SPAN/2) + 0.08; a1 = min(a + da, SPAN/2) - 0.08
        if a1 - a0 > 0.6:
            piedras.append((a0, a1 - a0, poly))
        a += da

# piedras del zócalo (bloques más largos)
for sgn in (-1, 1):
    x0, x1 = sorted([sgn*(W0-0.5), sgn*(W0+11)])
    poly = [(x0+0.6, ZB), (x1-0.6, ZB), (x1-0.6+ (0.8 if sgn>0 else -0.8)*0, ZB+9), (x0+0.6, ZB+9)]
    poly = [(x0, ZB), (x1, ZB), (x1, ZB+8.4), (x0, ZB+8.4)]
    poly = [(x0 - (1.2 if sgn<0 else 0), ZB), (x1 + (1.2 if sgn>0 else 0), ZB), (x1 + (0.6 if sgn>0 else 0), ZB+8.6), (x0 - (0.6 if sgn<0 else 0), ZB+8.6)]
    da = math.degrees(30 / (R + 25))
    a = -SPAN/2 + (da/2 if sgn > 0 else 0)
    while a < SPAN/2:
        a0 = max(a, -SPAN/2) + 0.08; a1 = min(a + da, SPAN/2) - 0.08
        if a1 - a0 > 0.6: piedras.append((a0, a1 - a0, poly))
        a += da

# dovelas del portal: anillo alrededor del hueco, dividido en cuñas
hl = [p for p in hueco.exterior.coords if p[1] >= ZB+9]
hl = sorted(set(hl), key=lambda p: (0 if p[0] < 0 else 1, p[1] if p[0] < 0 else -p[1]))
hline = LineString(hl)
dovelas = []
n_d = max(5, round(hline.length / 13)) | 1          # impar: queda clave al centro
for k in range(n_d):
    s0, s1 = k*hline.length/n_d + 0.5, (k+1)*hline.length/n_d - 0.5
    inner = recorrido(hline, s0, s1, 4)
    prof = 11.0 if k == n_d//2 else 9.5              # clave más grande
    outer = poly_offset_line(inner, prof)
    dovelas.append(poly_offset_line(inner, -0.0) + outer[::-1])

with open(sys.argv[3] if len(sys.argv) > 3 else "tunel_piedra_geo.scad", "w") as f:
    f.write("// GENERADO por gen/gen_tunel_piedra.py — no editar a mano\n")
    f.write(f"tp_span = {SPAN};\ntp_zb = {ZB};\ntp_alto = {ALTO};\n")
    f.write(f"tp_hueco = {fmt(list(hueco.exterior.coords))};\n")
    cpolys = [cuerpo] if cuerpo.geom_type == 'Polygon' else list(cuerpo.geoms)
    f.write("tp_cuerpo = [" + ",".join(fmt(list(p.exterior.coords)) for p in cpolys) + "];\n")
    f.write("tp_piedras = [" + ",".join(f"[{a:.3f},{d:.3f},{fmt(p)}]" for a, d, p in piedras) + "];\n")
    f.write("tp_dovelas = [" + ",".join(fmt(p) for p in dovelas) + "];\n")
print(len(piedras), "piedras,", len(dovelas), "dovelas, hiladas", n_hiladas, "cuerpo partes", len(cpolys))
