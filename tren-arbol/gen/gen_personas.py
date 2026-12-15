#!/usr/bin/env python3
"""Figuras detalladas de Juan José y Loreto para el vagón (sentados, mirando a +X, con gorro de Santa
y bufanda). Modelado con campos de distancia (SDF) y uniones suaves -> marching cubes -> STL cerrado,
con el hueco cuadrado para la espiga de la base.

uso: python3 gen_personas.py carpeta_salida [juanjo|loreto|todos] [paso_mm]
Requiere: numpy, scikit-image, trimesh, manifold3d, fast-simplification
"""
import sys, numpy as np, trimesh, fast_simplification
from skimage.measure import marching_cubes
from manifold3d import Manifold, Mesh

ESP, ESP_J, ESP_L = 4.0, 0.2, 2.8

# ---------------------------------------------------------------- primitivas (P: (N,3) float32)
def V(*a): return np.array(a, np.float32)
def length(p): return np.sqrt((p * p).sum(-1))
def sphere(P, c, r): return length(P - c) - r
def ellip(P, c, r):
    q = (P - c) / r
    k0 = length(q); k1 = length(q / r)
    return k0 * (k0 - 1.0) / np.maximum(k1, 1e-6)
def capsule(P, a, b, ra, rb=None):
    rb = ra if rb is None else rb
    pa, ba = P - a, b - a
    h = np.clip((pa @ ba) / (ba @ ba), 0, 1)
    return length(pa - h[:, None] * ba) - (ra + (rb - ra) * h)
def rbox(P, c, half, r):
    q = np.abs(P - c) - (half - r)
    return length(np.maximum(q, 0)) + np.minimum(q.max(-1), 0) - r
def torus(P, c, R, r, rot=None, sz=1.0):
    q = P - c
    if rot is not None: q = q @ rot          # rot: matriz cuyas columnas son los ejes locales
    xy = np.sqrt(q[:, 0] ** 2 + q[:, 1] ** 2) - R
    return np.sqrt(xy ** 2 + (q[:, 2] / sz) ** 2) - r
def rot_y(a):
    a = np.radians(a); c, s = np.cos(a), np.sin(a)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]], np.float32)
def smin(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b + (a - b) * h - k * h * (1 - h)
def smax(a, b, k): return -smin(-a, -b, k)
def U(k, *ds):
    d = ds[0]
    for e in ds[1:]: d = smin(d, e, k)
    return d
def ruido(P, amp, freq, seed=0):
    rng = np.random.default_rng(seed); n = 0
    for i in range(7):
        d = rng.normal(size=3); d /= np.linalg.norm(d)
        f = freq * (0.7 + 0.6 * rng.random())
        n = n + np.sin((P @ d.astype(np.float32)) * f + rng.random() * 6.28)
    return amp * n / 7 * 2.2

# ---------------------------------------------------------------- piezas de ropa / accesorios
def gorro_santa(P, base, R, H, atras=16, caida=1.0):
    """Gorro con la punta caída hacia atrás: cadena de tramos cónicos, borde de piel y pompón."""
    Rm = rot_y(-atras)                                   # inclina hacia la nuca
    q = (P - base) @ Rm
    pts = []
    for t in np.linspace(0, 1, 11):
        pts.append((V(-caida * R * 1.0 * t ** 2.4, 0, H * t - caida * 0.45 * R * t ** 3), R * (1 - t ** 1.3) * 0.98 + 0.5 * t))
    d = 1e9
    for (a, ra), (b, rb) in zip(pts[:-1], pts[1:]):
        d = np.minimum(d, capsule(q, a, b, ra, rb))
    d = smax(d, -(q[:, 2] + 0.2), 0.2)                   # corta lo que baja del borde
    borde = torus(q, V(0, 0, 0.2), R * 1.0, R * 0.2, sz=1.1) - ruido(q, 0.16, 5.5, 3)
    tip, _ = pts[-1]
    pom = sphere(q, tip + V(-0.3, 0, 0.2), R * 0.3) - ruido(q, 0.18, 5.0, 4)
    return U(0.25, d, borde, pom)

def bufanda(P, z, R, s, lado=-1):
    ang = np.arctan2(P[:, 1], P[:, 0])
    anillo = torus(P, V(0.3 * s, 0, z), R, 1.15 * s, sz=1.25) + 0.05 * s * np.sin(ang * 22)
    pts = [V(R * 0.7, lado * 1.6 * s, z - 0.4 * s), V(R * 0.95 + 0.6 * s, lado * 2.4 * s, z - 3.5 * s),
           V(R * 0.9 + 1.0 * s, lado * 2.9 * s, z - 6.8 * s)]
    cola = 1e9
    for a, b in zip(pts[:-1], pts[1:]):
        q = P.copy(); q[:, 0] = (q[:, 0] - a[0]) * 2.2 + a[0]        # aplana la tela (delgada en X)
        cola = np.minimum(cola, capsule(q, a, b, 1.25 * s, 1.15 * s))
    cola = cola + 0.05 * s * np.sin(P[:, 2] * 8 / s)                   # punto
    fleco = U(0.1, *[capsule(P, pts[-1] + V(0, lado * 0.0, 0) + V(0, (k - 1) * 0.75 * s, -0.5 * s),
                              pts[-1] + V(0.1, (k - 1) * 0.8 * s, -1.9 * s), 0.3 * s) for k in range(3)])
    return U(0.3 * s, anillo, cola, fleco)

# ---------------------------------------------------------------- persona
def persona(P, mujer=False):
    s = 1.0
    hc = V(0.8, 0, 31.5)
    # ---- cuerpo
    cojin = rbox(P, V(0, 0, 1.4), V(6.2, 5.6, 1.4), 1.0)
    cadera = ellip(P, V(-1.5, 0, 3.4), V(5.0, 6.0, 3.3))
    piernas = []
    for y in (-3.3, 3.3):
        rod = V(7.0, y, 5.4)
        piernas += [capsule(P, V(-1.0, y, 3.2), rod, 3.0, 2.6),
                    capsule(P, rod, V(12.0, y * 0.95, 2.0), 2.4, 1.9),
                    ellip(P, V(13.0, y * 0.95, 1.4), V(2.1, 1.5, 1.3))]            # zapato
    piernas = U(0.6, *piernas)
    vientre = ellip(P, V(-0.8, 0, 8.5), V(4.7, 6.0, 4.8))
    pecho = ellip(P, V(-0.4, 0, 15.0), V(4.5, 6.9, 5.4) * (V(0.97, 0.9, 1) if mujer else 1))
    hombros = U(0.8, *[capsule(P, V(-0.8, 0, 19.2), V(-0.9, y * 6.6, 18.6), 2.7) for y in (-1, 1)])
    torso = U(1.6, vientre, pecho, hombros)
    if mujer:   # busto suave
        torso = U(1.0, torso, *[sphere(P, V(2.6, y * 2.4, 14.6), 2.0) for y in (-1, 1)])
    # punto del chaleco: elástico en cintura y un friso navideño (rombos) en el pecho
    z = P[:, 2]
    elastico = np.where((z > 4.6) & (z < 6.6), 0.12 * np.sin(np.arctan2(P[:, 1], P[:, 0]) * 30), 0)
    friso_z = (z > 12.4) & (z < 14.4)
    rombo = (np.abs(((P[:, 1] + 20) % 2.4) - 1.2) + np.abs(z - 13.4)) < 1.0
    friso = np.where(friso_z & rombo & (P[:, 0] > 0), -0.22, 0) + np.where(friso_z & ~rombo & (P[:, 0] > 0), -0.05, 0)
    torso = torso + elastico + friso
    brazos = []
    for y in (-1, 1):
        hom, codo, mun = V(-1.0, y * 7.7, 18.6), V(0.4, y * 8.5, 11.0), V(6.2, y * 5.1, 7.0)
        brazos += [capsule(P, hom, codo, 2.3, 2.05), capsule(P, codo, mun, 2.0, 1.75),
                   torus(P - mun, V(-0.2, 0, 0), 1.6, 0.42, rot=_eje(mun - codo))]      # puño del chaleco
    brazos = U(0.5, *brazos)
    manos = []
    for y in (-1, 1):
        c = V(7.4, y * 4.6, 6.7)
        manos += [ellip(P, c, V(1.9, 1.35, 1.05)),
                  capsule(P, c + V(-0.4, -y * 0.9, 0.3), c + V(0.6, -y * 1.6, 0.5), 0.45),   # pulgar
                  *[capsule(P, c + V(0.9, y * (0.75 - 0.5 * k), -0.2), c + V(1.9, y * (0.8 - 0.55 * k), -0.9), 0.36) for k in range(4)]]
    manos = U(0.25, *manos)
    cuello = capsule(P, V(0.1, 0, 19), V(0.6, 0, 25.5), 2.35)
    cuerpo = U(0.8, cojin, cadera, piernas)
    cuerpo = U(1.0, cuerpo, torso)
    cuerpo = U(0.5, cuerpo, brazos)
    cuerpo = U(0.3, cuerpo, manos)
    cuerpo = U(1.0, cuerpo, cuello)

    # ---- cabeza
    if mujer:
        craneo = ellip(P, hc + V(-0.4, 0, 0.6), V(6.3, 5.8, 6.6))
        cara = ellip(P, hc + V(1.7, 0, -2.4), V(4.6, 4.3, 4.3))
        barbilla = sphere(P, hc + V(4.6, 0, -5.4), 1.3)
    else:
        craneo = ellip(P, hc + V(-0.4, 0, 0.6), V(6.5, 6.0, 6.8))
        cara = ellip(P, hc + V(1.6, 0, -2.6), V(4.9, 4.7, 4.5))
        barbilla = sphere(P, hc + V(4.6, 0, -5.7), 1.6)
    mejillas = U(0.5, *[sphere(P, hc + V(4.3, y * 2.7, -1.9), 1.8) for y in (-1, 1)])
    cabeza = U(1.6, craneo, cara)
    cabeza = U(1.0, cabeza, barbilla, mejillas)
    nariz = U(0.4, capsule(P, hc + V(5.8, 0, 0.5), hc + V(6.8 if not mujer else 6.6, 0, -1.3), 0.7, 0.85),
              *[sphere(P, hc + V(6.4, y * 0.75, -1.5), 0.62) for y in (-1, 1)])
    cejas = U(0.3, *[capsule(P, hc + V(5.25, y * 0.9, 2.0), hc + V(4.85, y * 3.6, 1.75 if not mujer else 2.0), 0.5 if not mujer else 0.38) for y in (-1, 1)])
    orejas = U(0.4, *[ellip(P, hc + V(-0.2, y * 5.8, -0.4), V(1.3, 0.8, 1.95)) for y in (-1, 1)])
    cabeza = U(0.6, cabeza, nariz)
    cabeza = U(0.5, cabeza, cejas, orejas)
    cabeza = smax(cabeza, -U(0.2, *[sphere(P, hc + V(0.2, y * 6.5, -0.3), 0.75) for y in (-1, 1)]), 0.3)    # concha de la oreja
    cuencas = U(0.2, *[sphere(P, hc + V(6.0, y * 2.3, 0.65), 1.25) for y in (-1, 1)])
    cabeza = smax(cabeza, -cuencas, 0.45)
    ojos = U(0.1, *[ellip(P, hc + V(4.75, y * 2.3, 0.6), V(1.0, 1.15, 1.0)) for y in (-1, 1)])
    cabeza = smin(cabeza, ojos, 0.15)
    sonrisa = 1e9
    arco = [V(5.75, -1.75, -3.0), V(6.15, -0.8, -3.45), V(6.25, 0, -3.55), V(6.15, 0.8, -3.45), V(5.75, 1.75, -3.0)]
    for a, b in zip(arco[:-1], arco[1:]):
        sonrisa = np.minimum(sonrisa, capsule(P, hc + a, hc + b, 0.33))
    cabeza = smax(cabeza, -sonrisa, 0.2)

    # ---- pelo
    rel = P - hc
    if not mujer:
        # corto, peinado hacia atrás; entradas suaves; patillas; barba corta y bigote
        casco = ellip(P, hc + V(-0.6, 0, 1.1), V(6.9, 6.35, 7.1)) - 0.07 * np.sin(rel[:, 1] * 6.0) - ruido(P, 0.05, 8, 7)
        linea = np.interp(rel[:, 0], [-8, -2.5, 1.5, 3.5, 8], [-4.8, -1.2, 0.2, 2.6, 3.4]) - rel[:, 2]
        tope = ellip(P, hc + V(2.5, 0.8, 5.4), V(3.4, 4.2, 2.0))
        pelo = smax(U(0.8, casco, tope), linea, 0.4)
        pelo = smax(pelo, -U(0.3, *[ellip(P, hc + V(-0.2, y * 5.9, -0.6), V(2.0, 2.5, 2.5)) for y in (-1, 1)]), 0.3)
        barba_cap = (U(1.6, ellip(P, hc + V(1.6, 0, -2.6), V(4.9, 4.7, 4.5)) - 0.26,
                       sphere(P, hc + V(4.6, 0, -5.7), 1.6 + 0.26), mejillas - 0.2))
        barba_mask = np.maximum(rel[:, 2] - (-1.2 - 0.25 * np.abs(rel[:, 0] - 5)), -rel[:, 0] - 0.5)
        barba = smax(barba_cap - ruido(P, 0.05, 10, 8), barba_mask, 0.3)
        barba = smax(barba, -sphere(P, hc + V(6.2, 0, -3.4), 1.25), 0.3)      # boca libre
        bigote = U(0.2, *[capsule(P, hc + V(6.35, 0, -2.45), hc + V(5.95, y * 1.85, -2.8), 0.42, 0.3) for y in (-1, 1)])
        pelo = U(0.25, pelo, barba, bigote)
    else:
        casco = ellip(P, hc + V(-0.5, 0, 0.9), V(6.75, 6.2, 7.0))
        linea = np.interp(rel[:, 0], [-8, 1.0, 3.6, 8], [-20, -2.0, 2.4, 3.0]) - rel[:, 2]
        cortinas = U(0.8, *[capsule(P, hc + V(0.2, y * 5.6, 0.5), hc + V(-1.0, y * 6.3, -11.0), 2.3, 2.0) for y in (-1, 1)])
        espalda = ellip(P, hc + V(-3.2, 0, -4.5), V(3.4, 6.6, 9.5))
        mecha = capsule(P, hc + V(1.0, -6.0, -6.5), hc + V(2.8, -5.0, -13.0), 1.9, 1.5)      # mechón sobre el hombro derecho
        largo = U(1.0, cortinas, espalda, mecha)
        largo = smax(largo, -(P[:, 2] - (hc[2] - 14.0)), 0.6)                               # termina sobre el pecho
        cara_libre = ellip(P, hc + V(4.6, 0, -1.6), V(5.2, 4.55, 7.0))
        largo = smax(largo, -cara_libre, 0.5)
        pelo = U(1.0, smax(casco, linea, 0.4), largo)
        ang = np.arctan2(rel[:, 1], rel[:, 0] + 2.0)
        pelo = pelo - 0.06 * np.sin(ang * 30 + rel[:, 2] * 0.15)
        raya = capsule(P, hc + V(4.5, 0, 5.2), hc + V(-2.0, 0, 7.6), 0.32)
        pelo = smax(pelo, -raya, 0.15)
    cabeza = U(0.3, cabeza, pelo)

    # ---- navidad
    gorro = gorro_santa(P, hc + V(-0.5, 0, 3.4 if not mujer else 3.6), 6.75 if not mujer else 6.6, 12.5, atras=14, caida=1.25)
    buf = bufanda(P, 20.6, 3.7, 1.0, lado=-1 if not mujer else 1)
    return U(0.3, cuerpo, U(0.2, cabeza, gorro), buf)

def _eje(v):
    """Matriz con columnas (u, w, v/|v|): el eje Z local apunta a lo largo de v."""
    v = v / np.linalg.norm(v); u = np.cross(v, [0, 0, 1]); u /= np.linalg.norm(u); w = np.cross(v, u)
    return np.stack([u, w, v], 1).astype(np.float32)

# ---------------------------------------------------------------- malla
def generar(nombre, mujer, escala, paso):
    lo, hi = V(-13, -12.5, -0.5), V(17, 12.5, 50)
    nx, ny, nz = ((hi - lo) / (paso / escala)).astype(int) + 1
    xs, ys, zs = [np.linspace(lo[i], hi[i], n, dtype=np.float32) for i, n in enumerate((nx, ny, nz))]
    vol = np.empty((nx, ny, nz), np.float32)
    X, Y = np.meshgrid(xs, ys, indexing="ij")
    for k0 in range(0, nz, 24):
        zz = zs[k0:k0 + 24]
        P = np.stack([np.repeat(X[..., None], len(zz), 2), np.repeat(Y[..., None], len(zz), 2),
                      np.broadcast_to(zz, (nx, ny, len(zz)))], -1).reshape(-1, 3)
        d = persona(P, mujer)
        d = np.maximum(d, -P[:, 2])                        # base plana en z = 0
        vol[:, :, k0:k0 + 24] = d.reshape(nx, ny, len(zz))
    vol = np.pad(vol, 1, constant_values=10.0)
    sp = (xs[1] - xs[0], ys[1] - ys[0], zs[1] - zs[0])
    v, f, _, _ = marching_cubes(vol, 0.0, spacing=sp)
    v = (v + lo - V(*sp)) * escala
    m = trimesh.Trimesh(v, f, process=True)
    if len(m.faces) > 160000:
        v2, f2 = fast_simplification.simplify(m.vertices.astype(np.float32), m.faces.astype(np.int64),
                                              target_reduction=1 - 160000 / len(m.faces))
        m = trimesh.Trimesh(v2, f2, process=True)
    mf = Manifold(Mesh(vert_properties=m.vertices.astype(np.float32), tri_verts=m.faces.astype(np.uint32)))
    hueco = Manifold.cube([ESP + 2 * ESP_J, ESP + 2 * ESP_J, ESP_L]).translate([-(ESP / 2 + ESP_J), -(ESP / 2 + ESP_J), -0.01])
    me = (mf - hueco).to_mesh()
    out = trimesh.Trimesh(me.vert_properties[:, :3], me.tri_verts, process=True)
    print(nombre, "caras", len(out.faces), "cerrado", out.is_watertight, "vol", round(out.volume / 1000, 2), "cm3",
          "x", out.bounds[:, 0].round(1), "y", out.bounds[:, 1].round(1), "z", out.bounds[:, 2].round(1))
    return out

if __name__ == "__main__":
    dst = sys.argv[1]; cual = sys.argv[2] if len(sys.argv) > 2 else "todos"; paso = float(sys.argv[3]) if len(sys.argv) > 3 else 0.11
    if cual in ("juanjo", "todos"): generar("juanjo", False, 1.0, paso).export(f"{dst}/familia_juanjo.stl")
    if cual in ("loreto", "todos"): generar("loreto", True, 0.92, paso).export(f"{dst}/familia_loreto.stl")
