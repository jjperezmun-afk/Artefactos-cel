// =====================================================================
//  Soporte de tren para árbol de Navidad  —  paramétrico (OpenSCAD)
//  Buje partido en el poste + 6 brazos + anillo de 12 segmentos.
//  Todo encaja por colas de milano verticales: sin tornillos ni herramientas.
//
//  Exportar una pieza:  openscad -D 'parte="brazo"' -o brazo.stl tren_arbol.scad
//  Partes: "buje_a", "buje_b", "brazo", "seg_a", "seg_b", "prueba", "ensamble"
// =====================================================================

parte = "ensamble";

// ---------- MEDIDAS A VERIFICAR (las del usuario) ----------
poste_d      = 23;    // diámetro del poste central del árbol (mm)
R            = 325;   // radio LÍNEA CENTRAL: (67,9 cm exterior medido − 3 cm de vía) / 2
R_brazo      = 345;   // radio para el que se imprimieron los brazos (v1). Se mantienen: el seg A
                      // lleva la ranura en la posición vieja, bajo el piso del canal.
via_ancho    = 30;    // ancho total de la vía incluyendo los "dientes" de los durmientes (mm)

// ---------- Ajustes de impresión ----------
holgura      = 0.15;  // juego por lado en colas de milano (0.25 quedó suelto en la prueba)
holgura_poste= 0.3;   // juego por lado entre buje y poste
via_holgura  = 1.5;   // juego por lado entre vía y canal

// ---------- Geometría ----------
n_brazos  = 6;
n_seg     = 2*n_brazos;       // segmentos de anillo (alternan A apoyado / B colgado)
brazo_h   = 22;               // alto del brazo
ala_w     = 14;               // ancho del ala inferior del brazo
ala_t     = 3;
alma_w    = 5;                // ancho del alma (nervio vertical)
alma_raiz = 9;                // alma más ancha en la raíz
pad       = 20;               // placa en la punta del brazo
// cola de milano brazo -> segmento A (horizontal, radial: traba hacia arriba)
cb_m      = 8;     // ancho abajo (boca)
cb_t      = 12;    // ancho arriba
cb_h      = 4.2;   // alto de la lengüeta
cb_blk_L  = 32;    // largo tangencial del bloque central del segmento A
cb_ext    = 10;    // el bloque central se alarga hacia el tronco: unión de ~19 mm
// Uniones en CUÑA (brazo-buje y brazo-segmento): entran holgadas y se aprietan al llegar al tope
cuna      = 0.3;   // ± ajuste por lado entre la entrada y el tope
cuna_c0   = 0.05;  // juego final por lado ya encajado

hub_r     = 45;               // radio exterior del buje (Ø90)
hub_piso  = 3;
hub_h     = brazo_h + hub_piso;
ranura_d  = 16;               // profundidad radial de la cola de milano del brazo
ranura_a  = 10;               // ancho en la boca
ranura_b  = 15;               // ancho al fondo

piso      = (R==R_brazo) ? 3 : 7;  // con brazos v1 y anillo más chico la ranura queda bajo el piso: piso grueso
labio     = 3;                // alto del borde lateral sobre el piso (vía ≈2 mm de alto)
pared     = 2.4;
blk       = 12;               // ancho radial de los bloques de unión
blk_L     = 16;               // largo tangencial de los bloques
cm_a      = 5;                // cola de milano segmentos: boca
cm_b      = 8;                // punta
cm_d      = 6;                // largo de la lengüeta

$fn = 64;
canal  = via_ancho + 2*via_holgura;
r_in   = R - canal/2 - pared;
r_out  = R + canal/2 + pared;
rb_in  = R_brazo - canal/2 - pared;   // r_in que usan los brazos
paso   = 360/n_seg;

// ---------------- utilidades ----------------
module sector(r1, r2, a1, a2, h) {
    n = 48;
    linear_extrude(h) polygon(concat(
        [for (i=[0:n]) r2*[cos(a1+(a2-a1)*i/n), sin(a1+(a2-a1)*i/n)]],
        [for (i=[n:-1:0]) r1*[cos(a1+(a2-a1)*i/n), sin(a1+(a2-a1)*i/n)]]));
}
// cola de milano: boca 'a' en y=0, punta 'b' en y=d, centrada en x=xc
module cola2d(xc, a, b, d) {
    polygon([[xc-a/2,-0.01],[xc+a/2,-0.01],[xc+b/2,d],[xc-b/2,d]]);
}

// ---------------- BUJE ----------------
module ranura_brazo2d() {   // en eje +X (trapecio convexo: sirve para hull)
    k = (ranura_b-ranura_a)/2/ranura_d;   // estrechamiento por mm
    polygon([[hub_r-ranura_d,-ranura_b/2],[hub_r-ranura_d,ranura_b/2],
             [hub_r+2,ranura_a/2-2*k],[hub_r+2,-ranura_a/2+2*k]]);
}
// sólido en cuña: offset que va de g0 (abajo) a g1 (arriba)
module cuna_vertical(h, g0, g1) {
    hull() { linear_extrude(0.01) offset(delta=g0) children(); translate([0,0,h-0.01]) linear_extrude(0.01) offset(delta=g1) children(); }
}
module buje_solido() {
    difference() {
        rotate_extrude($fn=128) offset(r=3) offset(r=-3) square([hub_r, hub_h]);
        // (el redondeo interior queda dentro del agujero del poste)
        translate([0,0,-1]) cylinder(d=poste_d+2*holgura_poste, h=hub_h+2);
        for (i=[0:n_brazos-1]) rotate(i*360/n_brazos)
            translate([0,0,hub_piso]) cuna_vertical(brazo_h, -cuna+cuna_c0, cuna+cuna_c0) ranura_brazo2d();
            translate([0,0,hub_piso+brazo_h-0.02]) linear_extrude(5) offset(delta=cuna+cuna_c0) ranura_brazo2d();
        // chaflán de entrada al poste
        translate([0,0,-0.01]) cylinder(d1=poste_d+2*holgura_poste+2, d2=poste_d+2*holgura_poste, h=1);
    }
}
a_corte = 180/n_brazos;               // plano de corte entre dos brazos
rj_hub  = (poste_d/2 + hub_r - ranura_d)/2 - 1;
module cuna(a1, a2) { sector(0, hub_r+5, a1, a2, hub_h+2); }
module lenguetas_buje(extra=0) {
    // lengüetas en las caras de corte, salen hacia la mitad B
    rotate(a_corte) mirror([0,1,0]) linear_extrude(hub_h)
        offset(delta=extra) cola2d(rj_hub, 5, 8, 5);
    rotate(a_corte+180) linear_extrude(hub_h)
        offset(delta=extra) cola2d(rj_hub, 5, 8, 5);
}
module buje_a() {
    intersection() { buje_solido(); translate([0,0,-1]) cuna(a_corte, a_corte+180); }
    lenguetas_buje();
}
module buje_b() {
    difference() {
        intersection() { buje_solido(); translate([0,0,-1]) cuna(a_corte+180, a_corte+360); }
        translate([0,0,-1]) scale([1,1,1.1]) lenguetas_buje(holgura);
    }
}

// ---------------- BRAZO (eje X radial, igual que en el buje) ----------------
module perfil_brazo2d(w) {   // (y, z) redondeado
    offset(r=1.2) offset(r=-2.4) offset(r=1.2) union() {
        translate([-ala_w/2, 0]) square([ala_w, ala_t]);
        translate([-w/2, 0]) square([w, brazo_h]);
    }
    translate([-ala_w/2+1, 0]) square([ala_w-2, 1]);
}
module brazo() {
    x0 = hub_r; x1 = R_brazo + pad/2; xp = rb_in-blk-cb_ext-2;
    intersection() { cuna_vertical(brazo_h, -cuna, cuna) ranura_brazo2d(); translate([0,-50,0]) cube([hub_r+0.5,100,50]); }
    hull() {   // raíz más ancha que se afina
        translate([x0,0,0]) rotate([90,0,90]) linear_extrude(1) perfil_brazo2d(alma_raiz);
        translate([x0+80,0,0]) rotate([90,0,90]) linear_extrude(1) perfil_brazo2d(alma_w);
    }
    translate([x0+80,0,0]) rotate([90,0,90]) linear_extrude(xp-x0-78) perfil_brazo2d(alma_w);
    // placa de punta con esquinas redondeadas
    hull() {
        linear_extrude(brazo_h-1) translate([xp,-pad/2]) offset(r=4) offset(r=-4) square([x1-xp, pad]);
        linear_extrude(brazo_h) translate([xp+1,-pad/2+1]) offset(r=3) offset(r=-3) square([x1-xp-2, pad-2]);
    }
    translate([0, 0, brazo_h]) cola_cuna(rb_in-blk-cb_ext+0.5, rb_in-2.5, 0);
}
module cola_brazo2d() {   // en plano (y,z), boca abajo (trapecio convexo)
    k = (cb_t-cb_m)/2/cb_h;
    polygon([[-cb_m/2+k,-1],[cb_m/2-k,-1],[cb_t/2,cb_h],[-cb_t/2,cb_h]]);
}
// cola de milano radial en cuña: más ancha en la entrada (hacia el tronco), justa en el tope
function g_cuna(x) = let(xo=rb_in-blk-cb_ext, xc=rb_in-2) cuna - 2*cuna*(x-xo)/(xc-xo);
module cola_cuna(xa, xb, extra) {
    hull() for (x=[xa, xb]) translate([x,0,0]) rotate([90,0,90]) linear_extrude(0.01) offset(delta=g_cuna(x)+extra) cola_brazo2d();
}
// perfil transversal redondeado (r, z): piso + banda interior + banda exterior
module perfil_anillo2d() {
    h = piso+labio;
    offset(r=0.8) offset(r=-1.6) offset(r=0.8) union() {
        translate([r_in, 0]) square([r_out-r_in, piso]);
        translate([r_in-blk, 0]) square([blk+pared, h]);
        translate([r_out-pared, 0]) square([blk+pared, h]);
    }
    // aristas de abajo rectas (cama de impresión)
    translate([r_in-blk+1, 0]) square([r_out-r_in+2*blk-2, 1]);
}
nieve_paso = 3.2;   // grados entre montoncitos de nieve
// ---- Enchufes estándar para decoración (2 por segmento, 24 en total) ----
// Agujero cuadrado en la banda exterior; cualquier decoración lleva un pin cuadrado (ver deco_base.scad)
pin_lado   = 5;     // lado del pin de la decoración
pin_largo  = 4.5;
enchufe_holg = 0.25;
enchufe_prof = 5;
enchufe_idx = [2, 6];   // posiciones (en vez de montoncito de nieve)
module seg_base() {
    a1 = -paso/2; a2 = paso/2;
    rotate(a1) rotate_extrude(angle=paso, $fn=360) perfil_anillo2d();
    // montoncitos de "nieve" sobre la banda exterior
    nb = floor(paso/nieve_paso);
    for (i=[0:nb-1]) if (len(search(i, enchufe_idx))==0) rotate(a1 + (i+0.5)*paso/nb)
        translate([r_out+blk/2-1, 0, piso+labio-0.6]) scale([1, 1.25, 0.55]) sphere(r=blk/2-0.5, $fn=32);
}
function ang_enchufes() = let(nb=floor(paso/nieve_paso)) [for (i=enchufe_idx) -paso/2 + (i+0.5)*paso/nb];
module enchufes() {
    for (a=ang_enchufes()) rotate(a) translate([r_out+blk/2-1, 0, piso+labio-enchufe_prof])
        translate([-(pin_lado/2+enchufe_holg), -(pin_lado/2+enchufe_holg), 0]) cube([pin_lado+2*enchufe_holg, pin_lado+2*enchufe_holg, 20]);
}
module colas_seg(extra=0, hacia_fuera=true) {
    for (s=[-1,1]) rotate(s*paso/2)
        scale([1, (hacia_fuera ? s : -s), 1])
            translate([0,0,-0.5]) linear_extrude(hacia_fuera ? piso+labio+1 : 40)
                offset(delta=extra) for (rc=[r_in-blk/2, r_out+blk/2]) cola2d(rc, cm_a, cm_b, cm_d);
}
module seg_a() {   // apoyado en un brazo: hembras en ambos extremos + bloque central con ranura
    ac = cb_blk_L/(r_in-blk/2)*180/PI/2;
    difference() {
        union() { seg_base(); if (R==R_brazo) hull() {   // bloque central alargado hacia el tronco
            sector(r_in-blk-cb_ext, r_in-blk+1, -ac, ac, piso+labio-1);
            sector(r_in-blk-cb_ext+1, r_in-blk+1, -ac+0.15, ac-0.15, piso+labio); } }
        colas_seg(holgura, false);
        enchufes();
        // ranura abierta hacia el centro del árbol y por abajo, cerrada hacia afuera (en cuña)
        cola_cuna(min(rb_in-blk-cb_ext, r_in-blk)-1.5, rb_in-2, cuna_c0);
    }
}
module seg_b() {   // colgado entre dos A: machos en ambos extremos
    difference() {
        union() {
            seg_base();
            intersection() { colas_seg(0, true); cylinder(r=r_out+blk+5, h=piso+labio); }
        }
        enchufes();
    }
}

// pieza corta para probar ancho de canal y ajuste de cola de milano
module prueba() {
    // extremo de un A + extremo del B vecino, ya encajados (se separan tirando hacia arriba)
    intersection() { seg_a(); sector(0, 999, paso/2-6, paso/2, 50); }
    rotate(paso) intersection() { seg_b(); sector(0, 999, -paso/2-2, -paso/2+6, 50); }
}

// ---------------- ENSAMBLE (solo visualización) ----------------
module ensamble() {
    color("ForestGreen", 0.35) translate([0,0,-300]) cylinder(d=poste_d, h=700);
    color("SteelBlue") buje_a();
    color("LightSteelBlue") buje_b();
    for (i=[0:n_brazos-1]) rotate(i*360/n_brazos) {
        color("Gold") translate([0,0,hub_piso]) brazo();
        color("Firebrick") translate([0,0,hub_h]) seg_a();
        color("IndianRed") rotate(paso) translate([0,0,hub_h]) seg_b();
    }
}

// ---------------- selección ----------------
// orientación de impresión: piso sobre la cama
if (parte=="buje_a") buje_a();
else if (parte=="buje_b") buje_b();
else if (parte=="brazo") rotate(45) translate([-(hub_r-ranura_d + R_brazo+pad/2)/2,0,0]) brazo(); // diagonal en la cama
else if (parte=="seg_a") translate([-R,0,0]) seg_a();
else if (parte=="seg_b") translate([-R,0,0]) seg_b();
else if (parte=="prueba") rotate(-paso/2) translate([-R,0,0]) prueba();
else if (parte=="choque_seg") intersection() { seg_a(); rotate(paso) seg_b(); }
else if (parte=="choque_buje") intersection() { buje_a(); buje_b(); }
else if (parte=="choque_brazo") intersection() { buje_solido(); translate([0,0,hub_piso]) brazo(); }
else if (parte=="union") { color("Firebrick") seg_a(); color("IndianRed") rotate(paso) translate([0,0,25]) seg_b(); color("Gold") translate([0,0,-brazo_h-15]) brazo(); }
else if (parte=="buje_exp") { color("SteelBlue") buje_a(); color("LightSteelBlue") translate([0,0,45]) buje_b(); color("ForestGreen",0.4) translate([0,0,-40]) cylinder(d=poste_d,h=160); for(i=[0:n_brazos-1]) color("Gold") rotate(i*360/n_brazos) translate([30,0,hub_piso+(i<3?0:45)+25]) intersection(){brazo(); translate([0,-20,0]) cube([150,40,40]);} }
else if (parte=="via") { ensamble(); color("DimGray") translate([0,0,hub_h+piso]) difference(){cylinder(r=R+via_ancho/2,h=2,$fn=200); translate([0,0,-1]) cylinder(r=R-via_ancho/2,h=4,$fn=200);} }
else if (parte=="prueba2") { translate([-(r_in-blk),0,0]) intersection(){seg_a(); translate([r_in-blk-cb_ext-1,-22,-1]) cube([28,44,20]);} translate([-(r_in-blk)+40,0,0]) intersection(){brazo(); translate([r_in-blk-cb_ext-2,-15,-1]) cube([30,30,40]);} }
else if (parte=="prueba3") { intersection(){ buje_a(); rotate(60) translate([20,-14,-1]) cube([40,28,40]); } translate([-20,-50,0]) intersection(){ brazo(); translate([0,-15,-1]) cube([hub_r+18,30,40]); } }
else if (parte=="prueba4") translate([-R,0,0]) intersection(){ seg_a(); sector(0, 999, -4, 4, 50); }   // trozo de A nuevo para probar en un brazo v1
else if (parte=="choque_cb") intersection(){ seg_a(); translate([0,0,-brazo_h]) brazo(); }
else if (parte=="perno") { color("Firebrick") translate([-25,0,22]) intersection(){seg_a(); translate([R-70,-40,-1]) cube([100,80,20]);} color("Gold") translate([0,0,-brazo_h]) intersection(){brazo(); translate([R-110,-30,-1]) cube([140,60,40]);} }
else if (parte!="none") ensamble();
