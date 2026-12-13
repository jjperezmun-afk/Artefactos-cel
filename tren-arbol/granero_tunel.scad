// =====================================================================
//  Granero navideño — "túnel" para el anillo v2 (R = 325). 2 colores.
//    pieza = "cuerpo"  → ROJO.   Muros + base. Parado, base en la cama, sin soportes.
//    pieza = "techo"   → BLANCO. Techo a la holandesa. Se imprime PARADO SOBRE UN EXTREMO.
//    pieza = "marcos"  → BLANCO. Fachada delantera (marco + puertas abiertas en X),
//                        trasera (marco simple) y marcos de ventanas. Planas, cara vista
//                        hacia la cama; se calzan con pestañas en agujeros del cuerpo.
//    pieza = "hojas"   → ROJO.   2 hojas de puerta (planas). Cuelgan de las bisagras abiertas hacia afuera.
//    pieza = "vista"   → montaje de referencia sobre el anillo
//  Se fija al anillo con 2 pines sueltos (pin.stl) en los enchufes de un segmento.
// =====================================================================
include <deco_base.scad>
deco  = "ninguna";
parte = "none";
pieza = "vista";

zb   = piso + labio;          // cima de las bandas
W    = 124;                   // ancho (radial)
L    = 100;                   // largo (a lo largo de la vía)
t    = 4;                     // espesor de muros
Hw   = 96;                    // alero (alto de los muros laterales)
xk   = 46;                    // quiebre del techo (medio ancho)
a1   = 60;  a2 = 30;          // pendiente del faldón bajo y del alto
zk   = Hw + (W/2-xk)*tan(a1); // altura del quiebre
Hp   = zk + xk*tan(a2);       // cumbrera (cara de abajo)
base_h  = 5;
hueco   = 18.5;               // medio ancho libre sobre la vía a la altura del zócalo
pw   = 58;  ph = 90;          // puerta: ancho y alto libre (sobre las bandas)
ven_w = 38; ven_h = 30; ven_z = 30;   // ventana lateral grande, muro EXTERIOR
lw = 14; lh = 22; lz = 108;   // ventanita del altillo (arco) en ambos frentes
dx   = -2;
vuelo_l = 6;  vuelo_s = 6;  e_techo = 4;
holg = 0.4;
e_m  = 2;                     // espesor de los marcos blancos
b    = 3.2;                   // ancho de las barras blancas
peg  = 2.4;  peg_l = 2.6;  peg_h = 0.2;   // pestañas de los marcos y juego por lado
$fn = 48;

// ---------- perfiles ----------
function zt(x) = abs(x) >= xk ? Hw + (W/2-abs(x))*tan(a1) : zk + (xk-abs(x))*tan(a2);
module frente2d() { polygon([[-W/2,0],[W/2,0],[W/2,Hw],[xk,zk],[0,Hp],[-xk,zk],[-W/2,Hw]]); }
module puerta2d() { translate([-pw/2, base_h]) square([pw, ph-base_h]); }
module altillo2d(e=0) { translate([0, lz]) offset(delta=e) { translate([-lw/2,0]) square([lw, lh-lw/2]); translate([0,lh-lw/2]) circle(lw/2); } }

// ---------- posiciones de pestañas (x, z) en cada frente ----------
pegs_frente = [[-pw/2-b/2, 20], [-pw/2-b/2, ph-6], [pw/2+b/2, 20], [pw/2+b/2, ph-6], [0, ph+b/2]];
pegs_tras   = [[-pw/2-b/2, 20], [-pw/2-b/2, ph-6], [pw/2+b/2, 20], [pw/2+b/2, ph-6], [0, ph+b/2]];
pegs_alt    = [[0, lz-b*0.4]];
pegs_ven    = [[-(ven_w/2+b/2), ven_z+ven_h/2], [ven_w/2+b/2, ven_z+ven_h/2]];   // (y, z) en el muro lateral

// ---------- CUERPO (rojo) ----------
module cuerpo_local() {
    difference() {
        union() {
            difference() {
                rotate([90,0,0]) translate([0,0,-L/2]) linear_extrude(L) frente2d();
                translate([-(W/2-t), -(L/2-t), t]) cube([W-2*t, L-2*t, 300]);
                // tablas verticales en los muros laterales
                for (sx=[-1,1]) for (y=[-L/2+6 : 7 : L/2-5]) translate([sx*W/2, y, base_h+2]) rotate(45) translate([-0.7,-0.7,0]) cube([1.4,1.4,Hw-base_h-4]);
            }
            translate([-W/2, -L/2, 0]) cube([W, L, base_h]);
            for (m=[0,1]) mirror([m,0,0]) bisagras();
        }
        for (m=[0,1]) mirror([m,0,0]) agujeros_bisagra();
        for (s=[-1,1]) translate([0, s*L/2, 0]) rotate([90,0,0]) linear_extrude(4*t, center=true) { puerta2d(); altillo2d(); }
        translate([W/2, 0, ven_z+ven_h/2]) cube([20, ven_w, ven_h], center=true);
        // agujeros de las pestañas
        for (p=concat(pegs_frente, pegs_alt)) translate([p[0], -L/2-0.01, p[1]]) agujero(true);
        for (p=concat(pegs_tras, pegs_alt))   translate([p[0],  L/2+0.01, p[1]]) agujero(false);
        for (p=pegs_ven) translate([W/2+0.01, p[0], p[1]]) rotate(-90) agujero(false);
    }
}
module agujero(frente) {   // cuadrado, hacia adentro del muro
    a = peg + 2*peg_h;
    translate([-a/2, frente ? 0 : -(peg_l+0.6), -a/2]) cube([a, peg_l+0.6, a]);
}

// ---------- PUERTAS ABIERTAS HACIA AFUERA ----------
// Cada hoja = panel ROJO + X BLANCA en cada cara. Se cuelga así (sin quitar el techo):
//   1) se apoya la espiga de abajo de la hoja en el agujero del taco inferior (la hoja cabe
//      bajo el taco superior), 2) se mete un PERNO suelto desde arriba por el taco superior
//      hasta el nudillo de la hoja. Las espigas son cuadradas: la hoja queda fija abierta.
abre  = 70;                    // ángulo de la hoja respecto de la pared (0 = pegada al muro)
hx    = pw/2 + b + 5.5;        // eje de la bisagra (x)
hy    = -L/2 - 5;              // eje de la bisagra (y), delante del muro
hz0   = base_h + 0.5;          // base de la hoja
hoja_w = 30; hoja_h = 80; hoja_e = 2.4;   // panel (X = ancho desde el eje, Y = alto, Z = espesor)
nk    = 7;                     // espesor del nudillo y de la espiga (eje de la bisagra en Z = nk/2)
esp_w = 3.2; esp_b = 3;        // espiga inferior: ancho (X) y largo
pern  = 3.0;                   // perno suelto (sección)
nud_l = 10;                    // largo del canal del nudillo superior
z_bis_t = hz0 + hoja_h + 4;    // base del taco superior: deja 4 mm para entrar la hoja levantada
tac   = 10;                    // lado de los tacos
e_x   = 1.6;                   // espesor de la X blanca
perno_l = 6 + 4 + 7;           // taco + hueco + dentro del nudillo
module taco(z0, h) { translate([hx-tac/2, hy-tac/2, z0]) cube([tac, -L/2-(hy-tac/2)+0.01, h]); }
module bisagras() { taco(0, base_h); taco(z_bis_t, 6); }
module agujeros_bisagra() {
    translate([hx, hy, base_h-esp_b-0.6]) rotate(-abre) translate([-(esp_w/2+peg_h), -(nk/2+peg_h), 0]) cube([esp_w+2*peg_h, nk+2*peg_h, esp_b+1]);
    translate([hx, hy, z_bis_t-1]) rotate(-abre) translate([-(pern/2+peg_h), -(pern/2+peg_h), 0]) cube([pern+2*peg_h, pern+2*peg_h, 9]);
}
pegs_x = [[hoja_w*0.4, 6], [hoja_w*0.8, hoja_h-6], [hoja_w*0.8, 6], [hoja_w*0.4, hoja_h-6]];
module panel_hoja() {   // plano, para imprimir tal cual
    difference() {
        union() {
            translate([-1.5, 0, 0]) cube([hoja_w+1.5, hoja_h, hoja_e]);
            translate([-esp_w/2, -esp_b, 0]) cube([esp_w, esp_b+0.01, nk]);                 // espiga inferior
            translate([-esp_w/2, -0.01, 0]) cube([esp_w, 6, nk]);                           // refuerzo de la espiga
            translate([-3.5, hoja_h-nud_l-2, 0]) cube([7, nud_l+2, nk]);                    // nudillo superior
        }
        translate([-(pern/2+peg_h), hoja_h-nud_l, nk/2-(pern/2+peg_h)]) cube([pern+2*peg_h, nud_l+1, pern+2*peg_h]);   // canal del perno
        for (p=pegs_x) translate([p[0], p[1], -1]) translate([-(peg/2+peg_h), -(peg/2+peg_h), 0]) cube([peg+2*peg_h, peg+2*peg_h, hoja_e+2]);
    }
}
module perno() {   // perno suelto con cabeza (se imprime acostado)
    cube([perno_l, pern, pern]);
    translate([-2, -1.5, 0]) cube([2, pern+3, pern]);
}
module x_hoja(lado=0) {  // X blanca, plana; pestañas hacia +Z. lado 0/1: una para cada cara
    x0 = 5.5; x1 = hoja_w - b/2; z0 = b/2; z1 = hoja_h - b/2; zm = hoja_h/2;
    linear_extrude(e_x) {
        barra([x0,z0],[x1,z0]); barra([x0,z1],[x1,z1]); barra([x0,zm],[x1,zm]);
        barra([x0,z0],[x0,z1]); barra([x1,z0],[x1,z1]);
        for (za=[[z0,zm],[zm,z1]]) { barra([x0,za[0]],[x1,za[1]]); barra([x1,za[0]],[x0,za[1]]); }
    }
    for (p=[pegs_x[2*lado], pegs_x[2*lado+1]]) translate([p[0]-peg/2, p[1]-peg/2, e_x]) cube([peg, peg, hoja_e-0.3]);
}
module hoja_puesta(con_panel=true, con_x=true, con_perno=false) {   // hoja derecha (la izquierda es su espejo)
    d = [cos(abre), -sin(abre)]; n = [-sin(abre), -cos(abre)];
    multmatrix([[d[0],0,n[0],hx],[d[1],0,n[1],hy],[0,1,0,hz0],[0,0,0,1]]) translate([0,0,-nk/2]) {
        if (con_panel) panel_hoja();
        if (con_x) { translate([0,0,hoja_e+e_x]) mirror([0,0,1]) x_hoja(0); translate([0,0,-e_x]) x_hoja(1); }
    }
    if (con_perno) translate([hx, hy, z_bis_t+6]) rotate(-abre) rotate([0,90,0]) translate([0,-pern/2,-pern/2]) perno();
}

// ---------- MARCOS (blanco), en el plano (x, z) del frente; +Y = hacia el muro ----------
module barra(p0, p1) { hull() { translate(p0) square(b, center=true); translate(p1) square(b, center=true); } }
module hoja2d(x0, x1) {   // hoja de puerta abierta: marco + travesaño + X en cada panel
    z0 = base_h+1; z1 = ph+b/2; zm = (z0+z1)/2;
    barra([x0,z0],[x1,z0]); barra([x0,z1],[x1,z1]); barra([x0,zm],[x1,zm]);
    barra([x0,z0],[x0,z1]); barra([x1,z0],[x1,z1]);
    for (za=[[z0,zm],[zm,z1]]) { barra([x0,za[0]],[x1,za[1]]); barra([x1,za[0]],[x0,za[1]]); }
}
module marco_puerta2d() { difference() { offset(delta=b) puerta2d(); puerta2d(); translate([-100,-50]) square([200, 50+base_h+1]); } }
module marco_altillo2d() { difference() { altillo2d(b*0.8); altillo2d(); } }
module con_pestanas(pegs) {
    linear_extrude(e_m) children();
    for (p=pegs) translate([p[0], p[1], e_m]) translate([-peg/2,-peg/2,0]) cube([peg, peg, peg_l]);
}
// piezas planas (para imprimir): XY = plano del frente, Z = hacia el muro
module fachada_frente() { con_pestanas(pegs_frente) marco_puerta2d(); }
module fachada_tras()   { con_pestanas(pegs_tras) marco_puerta2d(); }
module marco_alt()      { con_pestanas(pegs_alt) marco_altillo2d(); }
module marco_ven()      { con_pestanas(pegs_ven) difference() { translate([0, ven_z+ven_h/2]) square([ven_w+2*b, ven_h+2*b], center=true);
                                                             translate([0, ven_z+ven_h/2]) square([ven_w, ven_h], center=true); } }
// colocados sobre la casa
module marcos_local() {
    translate([0,-L/2,0]) multmatrix([[1,0,0,0],[0,0,1,0],[0,1,0,0]]) translate([0,0,-e_m]) { fachada_frente(); marco_alt(); }
    translate([0, L/2,0]) rotate([90,0,0]) translate([0,0,-e_m]) { fachada_tras(); marco_alt(); }
    translate([W/2,0,0]) multmatrix([[0,0,-1,0],[1,0,0,0],[0,1,0,0]]) translate([0,0,-e_m]) marco_ven();
}

// ---------- TECHO (blanco) ----------
z_alero = Hw - vuelo_s*tan(a1);
module bajo_techo2d() { polygon([[-W/2-vuelo_s-50, z_alero-50*tan(a1)], [-xk,zk], [0,Hp], [xk,zk], [W/2+vuelo_s+50, z_alero-50*tan(a1)]]); }
module techo2d() {
    intersection() {
        difference() { offset(delta=e_techo) bajo_techo2d(); bajo_techo2d(); }
        translate([-200, z_alero]) square([400, 300]);
    }
}
module costilla(p0, p1, d=6) {   // nervio triangular (45°) bajo un faldón, junto al frente
    n = [-(p1[1]-p0[1]), p1[0]-p0[0]] / norm(p1-p0);      // normal hacia abajo/adentro
    nn = n[1] > 0 ? -n : n;
    hull() {
        rotate([90,0,0]) linear_extrude(d, center=true) polygon([p0, p1, p1+nn*0.1, p0+nn*0.1]);
        rotate([90,0,0]) linear_extrude(0.1, center=true) polygon([p0+nn*d/2, p1+nn*d/2, p1+nn*(d/2+0.1), p0+nn*(d/2+0.1)]);
    }
}
module techo_local() {
    xi = W/2 - t - holg;
    rotate([90,0,0]) translate([0,0,-L/2-vuelo_l]) linear_extrude(L+2*vuelo_l) techo2d();
    for (s=[-1,1]) translate([0, s*(L/2 - t - holg - 3), 0]) intersection() {
        union() {
            costilla([-xi, zt(xi)], [-xk, zk]); costilla([-xk, zk], [0, Hp]);
            costilla([0, Hp], [xk, zk]);        costilla([xk, zk], [xi, zt(xi)]);
        }
        translate([-xi, -10, 0]) cube([2*xi, 20, 300]);
    }
}

// ---------- montaje ----------
module en_anillo() { translate([R+dx, 0, zb]) children(); }
module negativo_anillo() {
    nb = floor(paso/nieve_paso);
    for (k=[-1:1]) for (i=[0:nb-1]) if (len(search(i, enchufe_idx))==0)
        rotate(k*paso - paso/2 + (i+0.5)*paso/nb)
            translate([r_out+blk/2-1, 0, zb-0.6]) scale([1, 1.25, 0.55]) sphere(r=blk/2+0.4, $fn=24);
    for (a=ang_enchufes()) rotate(a) translate([r_out+blk/2-1, 0, zb-0.01])
        translate([-(pin_lado/2+enchufe_holg), -(pin_lado/2+enchufe_holg), 0]) cube([pin_lado+2*enchufe_holg, pin_lado+2*enchufe_holg, 30]);
    rotate(-20) rotate_extrude(angle=40, $fn=720) translate([R-hueco, zb-1]) square([2*hueco, base_h+2]);
}
module cuerpo() { difference() { en_anillo() cuerpo_local(); negativo_anillo(); } }

if (pieza=="cuerpo") translate([-(R+dx), 0, -zb]) cuerpo();
else if (pieza=="techo") translate([0, -z_alero-60, L/2+vuelo_l]) rotate([-90,0,0]) techo_local();
else if (pieza=="marcos") {   // BLANCO. Cara vista abajo (en la cama), pestañas hacia arriba
    fachada_frente();
    translate([0, -lz+ph+18, 0]) marco_alt();
    translate([70, 0, 0]) fachada_tras();
    translate([70, -lz+ph+18, 0]) marco_alt();
    translate([35, -(ven_z-b)+136, 0]) marco_ven();
    for (i=[0:3]) translate([110+(i%2)*36, (i<2 ? 0 : 88), 0]) x_hoja(i%2);
}
else if (pieza=="hojas") {    // ROJO. 2 paneles de puerta (planos) + 2 pernos
    for (i=[0,1]) translate([i*40, 0, 0]) panel_hoja();
    for (i=[0,1]) translate([80, 10+i*10, 0]) perno();
}
else if (pieza=="vista") {
    color([0.95,0.95,0.93]) for (k=[-1:1]) rotate(k*paso) seg_b();
    color([0.15,0.15,0.15]) translate([0,0,piso]) rotate(-25) rotate_extrude(angle=50, $fn=400) for (d=[-10,10]) translate([R+d-1,0]) square([2,3]);
    color([0.62,0.1,0.12]) cuerpo();
    color([0.97,0.97,0.97]) en_anillo() { techo_local(); marcos_local(); }
    en_anillo() for (m=[0,1]) mirror([m,0,0]) { color([0.62,0.1,0.12]) hoja_puesta(true, false, true); color([0.97,0.97,0.97]) hoja_puesta(false, true); }
}
