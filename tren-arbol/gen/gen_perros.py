#!/usr/bin/env python3
"""Adapta los modelos de perros (STL ya convertidos desde los 3MF del usuario) para el vagón:
orienta (nariz hacia +X), escala, quita la argolla de llavero, agrega gorro de Santa,
una placa fina bajo las patas y un hueco cuadrado abajo para la espiga de la base.

uso: python3 gen_perros.py poodle.stl jack.stl carpeta_salida
Requiere: trimesh, manifold3d, fast-simplification
"""
import sys, numpy as np, trimesh, fast_simplification
from manifold3d import Manifold, CrossSection

ESP, ESP_J, ESP_L = 4.0, 0.2, 2.8          # espiga de la base (lado), juego por lado, profundidad del hueco
PLACA = 1.2                                 # placa bajo las patas

# Parámetros por perro (en coordenadas del modelo original tras rotar, antes de escalar)
PERROS = {
    "benjamin": dict(alto=21.0, corte_z=None,  gorro_c=(14.0, 0, 66.0), gorro_r=16.0, inclina=-0.55),
    "federico": dict(alto=22.0, corte_z=88.5,  gorro_c=(14.5, 0, 80.5), gorro_r=17.0, inclina=-0.55),
}

def a_manifold(m):
    from manifold3d import Mesh
    return Manifold(Mesh(vert_properties=np.asarray(m.vertices, np.float32), tri_verts=np.asarray(m.faces, np.uint32)))

def a_trimesh(mf):
    me = mf.to_mesh()
    return trimesh.Trimesh(me.vert_properties[:, :3], me.tri_verts, process=True)

def gorro(c, r, inclina, atras=-18):
    """Gorro de Santa: cono rojo con la punta caída hacia atrás, borde (toro) y pompón.
    c, r ya escalados. Todo el gorro se inclina 'atras' grados (puesto hacia la nuca)."""
    h = r * 1.6
    cono = CrossSection.circle(r * 1.0, 48).extrude(h, 24, 0, (0.14, 0.14))
    def doblar(p):   # la punta se curva hacia atrás (-X) y baja un poco
        t = p[2] / h
        return (p[0] + inclina * r * 1.4 * t ** 2.2, p[1], p[2] - 0.25 * r * t ** 3)
    cono = cono.warp(doblar)
    relleno = Manifold.cylinder(r * 0.6, r * 0.8, r * 0.98, 40).translate([0, 0, -r * 0.6 + 0.01])   # baja dentro de la cabeza
    borde = CrossSection.circle(r * 0.22, 20).translate([r * 1.0, 0]).revolve(64)
    pt = doblar((0, 0, h))
    pom = Manifold.sphere(r * 0.30, 32).translate([pt[0] - r * 0.1, 0, pt[2] + r * 0.05])
    return (cono + relleno + borde + pom).rotate([0, atras, 0]).translate(list(c))

def procesar(src, nombre, p):
    m = trimesh.load(src)
    if len(m.faces) > 80000:
        v, f = fast_simplification.simplify(m.vertices.astype(np.float32), m.faces.astype(np.int64),
                                            target_reduction=1 - 60000 / len(m.faces))
        m = trimesh.Trimesh(v, f, process=True)
    m.apply_transform(trimesh.transformations.rotation_matrix(np.pi / 2, [0, 0, 1]))   # nariz -> +X
    m.apply_translation([0, 0, -m.bounds[0][2]])
    mf = a_manifold(m)
    top = p["corte_z"] if p["corte_z"] else m.bounds[1][2]
    if p["corte_z"]:   # quita la argolla del llavero
        mf = mf ^ Manifold.cube([400, 400, p["corte_z"]]).translate([-200, -200, 0])
    s = p["alto"] / top
    mf = mf.scale([s, s, s])
    c = tuple(np.array(p["gorro_c"]) * s)
    mf = mf + gorro(c, p["gorro_r"] * s, p["inclina"])
    # centrar en X/Y según la huella de las patas y apoyar sobre la placa
    t = a_trimesh(mf); v = t.vertices
    pie = v[v[:, 2] < 1.0]
    cx, cy = (pie[:, 0].min() + pie[:, 0].max()) / 2, (pie[:, 1].min() + pie[:, 1].max()) / 2
    lx, ly = pie[:, 0].max() - pie[:, 0].min(), pie[:, 1].max() - pie[:, 1].min()
    mf = mf.translate([-cx, -cy, PLACA - 0.3])
    placa = Manifold.cylinder(PLACA, 1.0, 1.0, 64).scale([lx / 2 + 1.5, ly / 2 + 1.5, 1])
    hueco = Manifold.cube([ESP + 2 * ESP_J, ESP + 2 * ESP_J, ESP_L]).translate([-(ESP / 2 + ESP_J), -(ESP / 2 + ESP_J), -0.01])
    mf = (mf + placa) - hueco
    out = a_trimesh(mf)
    print(nombre, "caras", len(out.faces), "cerrado", out.is_watertight, "medidas", out.extents.round(1),
          "x", out.bounds[:, 0].round(1), "huella", round(lx, 1), round(ly, 1))
    return out

if __name__ == "__main__":
    poodle, jack, dst = sys.argv[1:4]
    for nombre, src in (("benjamin", poodle), ("federico", jack)):
        procesar(src, nombre, PERROS[nombre]).export(f"{dst}/familia_{nombre}.stl")
