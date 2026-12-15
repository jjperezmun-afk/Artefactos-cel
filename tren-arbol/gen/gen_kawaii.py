#!/usr/bin/env python3
"""Juan José y Loreto en estilo "kawaii" (muñeco liso y gordito, cabeza grande y redonda, ojos de disco
con ranura, nariz de bolita, sonrisa grabada, orejas en C, pelo en mechones lisos con líneas grabadas,
gorro de Santa con la punta doblada y pompón). Sentados, mirando a +X. SDF -> marching cubes -> STL.

uso: python3 gen_kawaii.py carpeta_salida [juanjo|loreto|todos] [paso_mm]
"""
import sys, os, numpy as np, trimesh, fast_simplification
from skimage.measure import marching_cubes
from manifold3d import Manifold, Mesh
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gen_personas import V, length, sphere, ellip, capsule, torus, rot_y, smin, smax, U, _eje

ESP, ESP_J, ESP_L = 4.0, 0.2, 2.8
HC = V(0.6, 0, 19.5)                       # centro de la cabeza
RH = V(8.0, 8.3, 7.9)                      # radios de la cabeza

def ranura(d, g, w=0.3):  # resta una ranura suave (g = sdf de la línea, tubo)
    return smax(d, -g, w)

def cabeza_base(P, mujer):
    d = ellip(P, HC, RH)
    d = smin(d, ellip(P, HC + V(2.0, 0, -2.6), V(6.6, 7.4, 5.6)), 1.5)       # mofletes
    return d

def surf_x(y, z, mujer):
    """x de la superficie de la cara para cada (y, z) (bisección)."""
    y = np.atleast_1d(np.float32(y)); z = np.atleast_1d(np.float32(z))
    lo = np.full_like(y, HC[0]); hi = np.full_like(y, HC[0] + 14)
    for _ in range(30):
        mid = (lo + hi) / 2
        d = cabeza_base(np.stack([mid, y, z], -1), mujer)
        lo = np.where(d < 0, mid, lo); hi = np.where(d < 0, hi, mid)
    return lo

def punto_cara(y, z, mujer, dentro=0.0):
    return V(float(surf_x(y, z, mujer)[0]) - dentro, y, z)

def normal_cara(y, z, mujer):
    p = punto_cara(y, z, mujer); e = 0.05
    g = np.array([cabeza_base((p + V(*dd))[None], mujer)[0] - cabeza_base((p - V(*dd))[None], mujer)[0]
                  for dd in ((e, 0, 0), (0, e, 0), (0, 0, e))], np.float32)
    return g / np.linalg.norm(g)

def gorro(P, mujer):
    """Gorro de Santa: cono liso con la punta doblada hacia atrás y abajo, banda gruesa y pompón."""
    base = HC + V(-1.3, 0, 4.7); R = 8.3; H = 13.0
    Rm = rot_y(-12); q = (P - base) @ Rm
    pts = []
    for t in np.linspace(0, 1, 16):
        x = -7.5 * t ** 3.0; z = H * t - 4.8 * t ** 6
        pts.append((V(x, 0, z), R * (1 - 0.86 * t ** 1.15)))
    d = 1e9
    for (a, ra), (b, rb) in zip(pts[:-1], pts[1:]):
        d = np.minimum(d, capsule(q, a, b, ra, rb))
    d = smin(d, sphere(q, pts[-1][0], pts[-1][1] * 1.15), 0.4)
    d = smax(d, -(q[:, 2] + 0.3), 0.3)
    banda = torus(q, V(0, 0, 0.5), R * 0.98, 1.35, sz=1.2)
    pom = sphere(q, pts[-1][0] + V(-1.6, 0, -1.2), 2.2)
    d = U(0.35, d, banda, pom)
    d = ranura(d, torus(q, V(0, 0, 2.25), R * 0.93, 0.22), 0.15)         # línea sobre la banda
    # copos en relieve (se pintan blancos)
    for t, ang in ((0.32, 25), (0.36, -35), (0.55, 5), (0.30, 160), (0.5, 200), (0.62, -60)):
        i = int(t * 15); a, r = pts[i]
        c = a + V(np.cos(np.radians(ang)) * r, np.sin(np.radians(ang)) * r, 0)
        d = smin(d, sphere(q, c, 0.65), 0.2)
    return d

def bufanda(P, s):
    ang = np.arctan2(P[:, 1], P[:, 0])
    anillo = torus(P, V(0.4, 0, 11.8), 5.0, 1.5, sz=1.1)
    cola = capsule(P, V(4.6, -2.6, 11.2), V(6.0, -3.4, 6.0), 1.25, 1.35)
    q = P.copy(); q[:, 0] = (q[:, 0] - 5.3) * 1.9 + 5.3
    cola = capsule(q, V(5.3, -2.6, 11.2), V(5.9, -3.4, 6.0), 1.4, 1.5)
    d = U(0.4, anillo, cola)
    for zz in (8.6, 7.6):   # rayas de la cola
        d = ranura(d, capsule(P, V(4, -5.5, zz), V(8, -1, zz), 0.2), 0.12)
    return d

def persona(P, mujer):
    # ---- cuerpo gordito tipo campana, piernas cortas y zapatos con suela al frente
    cuerpo = U(2.0, ellip(P, V(-0.4, 0, 4.6), V(6.2, 6.6, 5.4)), ellip(P, V(-0.2, 0, 9.5), V(5.2, 5.9, 4.4)))
    cuerpo = ranura(cuerpo, torus(P, V(-0.3, 0, 2.6), 6.15, 0.25), 0.15) if False else cuerpo
    piernas, zapatos = [], []
    for y in (-1, 1):
        piernas.append(capsule(P, V(1.5, y * 3.1, 2.7), V(7.6, y * 3.9, 2.6), 2.55, 2.4))
        zapatos.append(ellip(P, V(9.0, y * 4.1, 3.1), V(1.9, 2.15, 2.9)))
    piernas = U(0.6, *piernas); zapatos = U(0.2, *zapatos)
    for y in (-1, 1):   # suela marcada
        zapatos = ranura(zapatos, torus(P - V(9.2, y * 4.1, 3.1), V(0, 0, 0), 2.0, 0.22, rot=_eje(V(1, 0, 0))), 0.15)
    brazos, manos = [], []
    for y in (-1, 1):
        hom, mano = V(-0.3, y * 5.5, 11.4), V(5.4, y * 2.9, 6.6)
        brazos.append(capsule(P, hom, mano + V(-0.9, y * 0.3, 0.4), 2.25, 2.0))
        manos.append(sphere(P, mano, 1.75))
    brazos = U(0.6, *brazos); manos = U(0.2, *manos)
    for y in (-1, 1):   # puño del chaleco
        m0 = V(4.1, y * 3.3, 7.1)
        brazos = smin(brazos, torus(P - m0, V(0, 0, 0), 1.85, 0.45, rot=_eje(V(5.4, y * 2.9, 6.6) - V(-0.3, y * 5.5, 11.4))), 0.2)
    d = U(0.9, cuerpo, piernas)
    d = U(0.5, d, zapatos)
    d = U(0.7, d, brazos)
    d = U(0.3, d, manos)
    d = ranura(d, torus(P, V(-0.3, 0, 0.0), 6.1, 0.01), 0.01) if False else d

    # ---- cabeza
    cab = cabeza_base(P, mujer)
    cab = smin(cab, sphere(P, punto_cara(0, 18.0, mujer, 0.15), 1.15), 0.3)          # nariz de bolita
    for y in (-1, 1):                                                                # orejas en C
        oc = V(0.4, y * 8.1, 18.6)
        cab = smin(cab, ellip(P, oc, V(1.7, 1.15, 2.2)), 0.5)
        cab = ranura(cab, torus(P - (oc + V(0.2, y * 0.95, 0)), V(0, 0, 0), 0.95, 0.27, rot=_eje(V(0, y, 0)), sz=1.2), 0.15)
    for y in (-3.3, 3.3):                                                            # ojos: disco con ranura
        n = normal_cara(y, 20.0, mujer); p = punto_cara(y, 20.0, mujer)
        cab = ranura(cab, torus(P - p, V(0, 0, 0), 1.55, 0.3, rot=_eje(n)), 0.15)
        cab = smin(cab, ellip(P - (p - n * 0.55), V(0, 0, 0), V(1.0, 1.0, 1.0)) if False else sphere(P, p - n * 0.62, 1.25), 0.15)
    sonr = 1e9                                                                       # sonrisa grabada
    ys = np.linspace(-2.5, 2.5, 9)
    pts = [punto_cara(y, 15.5 + 0.17 * y * y, mujer) for y in ys]
    for a, b in zip(pts[:-1], pts[1:]):
        sonr = np.minimum(sonr, capsule(P, a, b, 0.3))
    for y in (-2.75, 2.75):
        pz = 15.5 + 0.17 * 2.5 * 2.5 + 0.35
        sonr = np.minimum(sonr, sphere(P, punto_cara(y, pz, mujer), 0.32))
    cab = ranura(cab, sonr, 0.12)

    # ---- pelo
    rel = P - HC
    if not mujer:
        # flequillo corto peinado de lado, en mechones con líneas grabadas
        casco = ellip(P, HC + V(-0.2, 0, 0.5), RH + 0.75)
        linea = 2.4 + 0.75 * np.abs(np.sin(rel[:, 1] * 0.9 + 0.6)) - 0.08 * rel[:, 1]       # borde del flequillo
        lim = np.where(rel[:, 0] > 2.0, linea, np.interp(rel[:, 0], [-9, -3, 2.0], [-5.0, -0.6, 2.2]))
        pelo = smax(casco, lim - rel[:, 2], 0.35)
        pelo = smax(pelo, -U(0.3, *[ellip(P, V(0.4, y * 8.1, 18.6), V(2.4, 3.0, 2.9)) for y in (-1, 1)]), 0.3)
        u = rel[:, 1] * 0.85 + (rel[:, 2] - 2) * 0.55
        g = np.abs(np.sin(u * np.pi / 2.7))
        pelo = pelo + 0.32 * np.clip(1 - g / 0.16, 0, 1) ** 0.7
        # barba corta: banda lisa por la mandíbula, con líneas
        barba = smax(cabeza_base(P, mujer) - 0.65, rel[:, 2] - (-5.0 + 0.065 * rel[:, 1] ** 2), 0.3)
        barba = smax(barba, -rel[:, 0] + 0.5, 0.3)
        barba = smax(barba, -(rel[:, 2] + 3.0 - 0.2 * np.abs(rel[:, 1])) , 0.3) if False else barba
        barba = barba + 0.25 * np.clip(1 - np.abs(np.sin(rel[:, 1] * np.pi / 2.0)) / 0.14, 0, 1)
        cab = U(0.25, cab, pelo, barba)
        cab = ranura(cab, sonr, 0.12)
    else:
        # pelo largo: flequillo abierto al centro, cae a los lados y por la espalda en ondas
        casco = ellip(P, HC + V(-0.3, 0, 0.5), RH + 0.85)
        linea = 1.6 + 1.6 * np.clip(1 - np.abs(rel[:, 1]) / 4.5, 0, 1) ** 0.6 * 0 + 0.9 * np.abs(rel[:, 1]) / 4.5
        lim = np.where(rel[:, 0] > 2.5, np.minimum(2.6 - 0.18 * np.abs(rel[:, 1]) ** 1.3 + 1.2 * np.exp(-rel[:, 1] ** 2 / 2), 2.9), -30)
        frente = smax(casco, lim - rel[:, 2], 0.35)
        lados = U(1.0, *[capsule(P, HC + V(-0.5, y * 7.3, 1.0), HC + V(-1.6, y * 6.9, -12.5), 2.6, 2.3) for y in (-1, 1)])
        espalda = ellip(P, HC + V(-4.0, 0, -6.0), V(4.0, 7.6, 11.0))
        largo = U(1.2, lados, espalda)
        largo = smax(largo, -(P[:, 2] - 6.2), 0.8)                                       # termina en la espalda
        largo = smax(largo, -ellip(P, HC + V(5.0, 0, -2.5), V(6.5, 6.4, 8.0)), 0.6)       # cara libre
        pelo = U(1.0, frente, largo)
        ang = np.arctan2(rel[:, 1], rel[:, 0] + 3.0)
        u = ang * 3.4 + 0.3 * np.sin(rel[:, 2] * 0.5)                                    # ondas
        g = np.abs(np.sin(u * np.pi / 1.0))
        surco = np.clip(1 - g / 0.15, 0, 1) ** 0.7 * (rel[:, 2] < 2.4)
        pelo = pelo + 0.32 * surco
        # flequillo: líneas desde la raya
        g2 = np.abs(np.sin((rel[:, 1] * 1.1 - np.sign(rel[:, 1]) * (rel[:, 2] - 6) * 0.45) * np.pi / 2.6))
        pelo = pelo + 0.32 * np.clip(1 - g2 / 0.14, 0, 1) ** 0.7 * (rel[:, 2] > 1.5) * (rel[:, 0] > 1)
        pelo = ranura(pelo, capsule(P, HC + V(8.6, 0, 3.6), HC + V(1.0, 0, 9.4), 0.3), 0.12)   # raya al medio
        cab = U(0.25, cab, pelo)

    d = U(0.8, d, cab)
    d = U(0.3, d, gorro(P, mujer))
    d = U(0.4, d, bufanda(P, 1.0))
    return d

def generar(nombre, mujer, escala, paso):
    lo, hi = V(-15, -12, -0.5), V(14, 12, 44)
    nx, ny, nz = ((hi - lo) / (paso / escala)).astype(int) + 1
    xs, ys, zs = [np.linspace(lo[i], hi[i], n, dtype=np.float32) for i, n in enumerate((nx, ny, nz))]
    vol = np.empty((nx, ny, nz), np.float32)
    X, Y = np.meshgrid(xs, ys, indexing="ij")
    for k0 in range(0, nz, 24):
        zz = zs[k0:k0 + 24]
        P = np.stack([np.repeat(X[..., None], len(zz), 2), np.repeat(Y[..., None], len(zz), 2),
                      np.broadcast_to(zz, (nx, ny, len(zz)))], -1).reshape(-1, 3)
        dd = np.maximum(persona(P, mujer), -P[:, 2])
        vol[:, :, k0:k0 + 24] = dd.reshape(nx, ny, len(zz))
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
    dst = sys.argv[1]; cual = sys.argv[2] if len(sys.argv) > 2 else "todos"; paso = float(sys.argv[3]) if len(sys.argv) > 3 else 0.1
    if cual in ("juanjo", "todos"): generar("juanjo", False, 1.0, paso).export(f"{dst}/familia_juanjo.stl")
    if cual in ("loreto", "todos"): generar("loreto", True, 0.92, paso).export(f"{dst}/familia_loreto.stl")
