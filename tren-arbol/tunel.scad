// Túnel de montaña nevada para un tramo del anillo.
// Se monta sobre un segmento B (centrado en él) y se fija con 2 pines
// en los enchufes de la banda exterior. Se imprime parado sobre su base,
// sin soportes: el techo del túnel es en ojiva (≤45°).
include <deco_base.scad>

tunel_span   = 30;     // grados que cubre (30 = un segmento)
tunel_alto   = 100;    // altura libre interior sobre la base del anillo (mm)
tunel_ancho  = 62;     // ancho libre interior sobre la altura de la vía (mm)
monte_alto   = 135;    // altura de la montaña
holg_anillo  = 0.4;    // juego entre la montaña y el anillo

// --- perfil del hueco del túnel (r relativo a R, z) ---
module hueco2d() {
    w = tunel_ancho/2; w0 = (r_out - r_in)/2 + 0.5; zp = tunel_alto - w;   // arranque de la ojiva
    polygon([[-w0,-20],[w0,-20],[w0, piso+labio],[w, piso+labio+(w-w0)],
             [w, zp], [w*0.9, zp+w*0.42], [w*0.66, zp+w*0.7], [w*0.33, zp+w*0.88], [0, zp+w],
             [-w*0.33, zp+w*0.88], [-w*0.66, zp+w*0.7], [-w*0.9, zp+w*0.42], [-w, zp],
             [-w, piso+labio+(w-w0)], [-w0, piso+labio]]);
}
// marco de piedra del portal (un poco más grande que el hueco)
module portal2d() { difference() { offset(r=6) hueco2d(); hueco2d(); translate([-100,-50]) square([200,50+piso+labio]); } }

// negativo del anillo (3 segmentos) para que la montaña calce encima
module anillo_negativo() {
    nb = floor(paso/nieve_paso);
    rotate(-paso*1.5) rotate_extrude(angle=paso*3, $fn=540)
        offset(delta=holg_anillo) union() { perfil_anillo2d(); translate([r_in-blk, -30]) square([r_out-r_in+2*blk, 30]); }
    for (k=[-1:1]) for (i=[0:nb-1]) if (len(search(i, enchufe_idx))==0)
        rotate(k*paso - paso/2 + (i+0.5)*paso/nb)
            translate([r_out+blk/2-1, 0, piso+labio-0.6]) scale([1, 1.25, 0.55]) sphere(r=blk/2+0.2, $fn=32);
}

module monte_bruto() {
    // varias "cumbres" (semiesferas) en hull: laderas sin voladizos
    pk = [ // [ángulo, desplazamiento radial, radio, alto]
        [-tunel_span/2+3, 8, 48, 70], [tunel_span/2-3, 4, 50, 80],
        [-3, 18, 55, monte_alto], [5, -6, 45, monte_alto*0.85], [0, 40, 40, 60]];
    hull() for (p=pk) rotate(p[0]) translate([R+p[1], 0, 0]) scale([1, 1, p[3]/p[2]]) sphere(r=p[2], $fn=48);
}

module tunel() {
    difference() {
        intersection() {
            monte_bruto();
            translate([0,0,0]) cylinder(r=1000, h=500);          // nada bajo z=0 (cama)
        }
        anillo_negativo();
        rotate(-tunel_span) rotate_extrude(angle=tunel_span*2, $fn=540) translate([R,0]) hueco2d();
        // enchufes para los pines, sobre la banda exterior
        for (a=ang_enchufes()) rotate(a) translate([r_out+blk/2-1, 0, piso+labio]) enchufe_deco();
    }
    // marcos de piedra en las dos bocas
    for (s=[-1,1]) intersection() {
        rotate(s*(tunel_span/2+2)) translate([0,0,0]) rotate([90,0,0]) translate([R,0,-4]) linear_extrude(8) portal2d();
        difference() { monte_bruto(); rotate(-tunel_span) rotate_extrude(angle=tunel_span*2, $fn=540) translate([R,0]) hueco2d(); }
        cylinder(r=1000, h=500);
    }
}

vista = "pieza";
if (parte=="none") {
    if (vista=="pieza") translate([-R,0,0]) tunel();
    else {   // montado sobre el anillo, con el tren
        color("white") { seg_b(); rotate(paso) seg_a(); rotate(-paso) seg_a(); }
        color([0.92,0.94,0.97]) tunel();
    }
}
