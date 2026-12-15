// Túnel de piedra para un tramo del anillo (cubre una curva completa de vía, 36°).
// Se apoya sobre las bandas del anillo y se fija con 2 pines en los enchufes.
// Se imprime parado, sin soportes (techo en ojiva). Geometría de piedras en
// tunel_piedra_geo.scad (regenerar con: python3 gen/gen_tunel_piedra.py ALTO ANCHO tunel_piedra_geo.scad)
include <deco_base.scad>
include <tunel_piedra_geo.scad>
deco = "ninguna";   // no dibujar el pino de ejemplo de deco_base

holg_anillo = 0.4;
port_esp    = 7;      // espesor de las dovelas del portal (mm, en sentido de la vía)

module en_anillo(a0, da, poly) { rotate(a0) rotate_extrude(angle=da, $fn=720) translate([R,0]) polygon(poly); }

module anillo_negativo() {
    nb = floor(paso/nieve_paso);
    rotate(-paso*1.5) rotate_extrude(angle=paso*3, $fn=540)
        offset(delta=holg_anillo) union() { perfil_anillo2d(); translate([r_in-blk, -30]) square([r_out-r_in+2*blk, 30]); }
    for (k=[-1:1]) for (i=[0:nb-1]) if (len(search(i, enchufe_idx))==0)
        rotate(k*paso - paso/2 + (i+0.5)*paso/nb)
            translate([r_out+blk/2-1, 0, piso+labio-0.6]) scale([1, 1.25, 0.55]) sphere(r=blk/2+0.3, $fn=24);
}

module tunel_piedra() {
    difference() {
        union() {
            for (c=tp_cuerpo) en_anillo(-tp_span/2, tp_span, c);
            for (p=tp_piedras) en_anillo(p[0], p[1], p[2]);
            for (s=[-1,1]) for (d=tp_dovelas) {
                da = port_esp/(R+30)*180/PI;
                en_anillo(s>0 ? tp_span/2-da : -tp_span/2, da, d);
            }
        }
        anillo_negativo();
        rotate(-tp_span) rotate_extrude(angle=tp_span*2, $fn=720) translate([R,0]) polygon(tp_hueco);
        for (a=ang_enchufes()) rotate(a) translate([r_out+blk/2-1, 0, piso+labio]) enchufe_deco();
        translate([0,0,-50]) cylinder(r=1000, h=50+tp_zb-0.01);   // nada bajo la cima de las bandas
    }
}
vista = "pieza";
if (parte=="none") {
    if (vista=="pieza") translate([-R,0,-tp_zb]) tunel_piedra();   // base sobre la cama
    else tunel_piedra();
}
