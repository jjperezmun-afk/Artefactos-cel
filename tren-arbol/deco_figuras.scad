// Decoraciones detalladas, cada pieza de UN solo color (impresora de 1 extrusor).
// Coordenadas locales del enchufe: +X = hacia afuera del árbol, Y = a lo largo de la vía, Z = sobre la banda.
include <deco_base.scad>
deco  = "ninguna";
pieza = "ninguna";   // mono_nieve | cartel_letrero | cartel_base | puente
texto_cartel = "NAVIDAD 2026";
$fn = 48;

// ================= MUÑECO DE NIEVE (blanco, una pieza) =================
module mono_nieve() {
    cx = 16;     // corrido hacia afuera para no tocar el tren
    difference() {
        union() {
            base_deco(l=34, w=26, h=3, dx=12);
            translate([cx,0,0]) {
                // montículo de nieve en la base
                translate([0,0,3]) scale([1,1,0.35]) sphere(14);
                // cuerpo: 3 bolas (la de abajo truncada para que no tenga voladizo)
                translate([0,0,13]) sphere(11.5);
                translate([0,0,29]) sphere(8.5);
                translate([0,0,42]) sphere(6.5);
                // botones (hacia afuera)
                for (z=[24,30,36]) translate([0,0,z]) rotate([0,90-((z-29)*4),0]) translate([0,0,8.3]) sphere(1.3);
                // nariz de zanahoria, apuntando hacia afuera y algo arriba
                translate([5.5,0,42]) rotate([0,65,0]) cylinder(r1=1.5, r2=0.3, h=7, $fn=16);
                // bufanda: anillo + cola que cuelga
                translate([0,0,36.2]) rotate_extrude($fn=48) translate([6.3,0]) scale([1,1.3]) circle(1.8, $fn=16);
                translate([3.5,-4,24]) rotate([0,8,-30]) difference() {
                    cube([2.5,5,12]);
                    for (y=[1,2.5,4]) translate([-1,y,-0.1]) cube([5,0.5,3]);   // flecos
                }
                // sombrero de copa
                translate([0,0,47]) { cylinder(r=7.5, h=1.4); cylinder(r=5, h=10);
                    translate([0,0,2.2]) cylinder(r=5.4, h=2); }       // cinta
                // brazos de ramita, inclinados hacia arriba (sin voladizo)
                for (s=[-1,1]) translate([0, s*7.5, 30]) rotate([s*-48,0,0]) {
                    cylinder(r=1.1, h=13, $fn=12);
                    translate([0,0,9]) rotate([s*-35,0,0]) cylinder(r=0.8, h=6, $fn=10);
                    translate([0,0,11]) rotate([s*30,0,0]) cylinder(r=0.8, h=5, $fn=10);
                }
            }
        }
        // ojos y boca grabados (se ven por sombra, o se pintan con plumón)
        translate([cx,0,42]) {
            for (y=[-2.4,2.4]) rotate([0,-12,0]) translate([6.2,y,1.8]) sphere(1.1, $fn=12);
            for (a=[-30:15:30]) rotate([0,0,a]) rotate([0,-62,0]) translate([0,0,6.4]) sphere(0.7, $fn=10);
        }
        translate([0,0,-10]) cube([200,200,20], center=true);   // nada bajo la base
    }
}

// ================= CARTEL (letrero + base) =================
cart_w = 96;  cart_h = 22;  cart_e = 3;    // tablero
post_y = 40;  post_w = 5;   post_hh = 46;  // postes
cart_x = 22;                                // distancia hacia afuera del enchufe
module copo2d(r=4) { for (a=[0:60:300]) rotate(a) { translate([-0.45,0]) square([0.9,r]); translate([0,r*0.6]) rotate(45) translate([-0.35,0]) square([0.7,r*0.4]); translate([0,r*0.6]) rotate(-45) translate([-0.35,0]) square([0.7,r*0.4]); } circle(0.9); }
// letrero en 2D (plano y,z) — se imprime acostado
module letrero_contorno2d() { offset(delta=0.05) offset(delta=-0.05) letrero_contorno2d_raw(); }
module letrero_contorno2d_raw() {
    translate([-cart_w/2, post_hh-cart_h]) offset(r=2) offset(r=-2) square([cart_w, cart_h]);   // tablero
    translate([0, post_hh-1.3]) intersection() { scale([1,0.3]) circle(cart_w*0.32, $fn=96); translate([-60,0]) square([120,20]); } // copete
    for (s=[-1,1]) translate([s*post_y-post_w/2, -4]) square([post_w, post_hh+1.7]);   // postes + espiga
    for (s=[-1,1]) translate([s*post_y, post_hh+2.3]) circle(3.4, $fn=40);                     // remates
}
module relieve2d() {
    translate([0, post_hh-cart_h/2]) text(texto_cartel, size=7.2, halign="center", valign="center", font="DejaVu Sans:style=Bold");
    translate([-cart_w/2, post_hh-cart_h]) difference() { offset(r=2) offset(r=-2) square([cart_w, cart_h]); translate([1.6,1.6]) offset(r=1) offset(r=-1) square([cart_w-3.2, cart_h-3.2]); }
    translate([0, post_hh+4.2]) rotate(90) circle(3, $fn=5);
    for (s=[-1,1]) translate([s*post_y, 12]) copo2d(4.2);
}
module cartel_letrero() {   // impreso acostado: cara con letras hacia arriba
    // relieve de 1 mm (marco, texto, copos, estrella): cambio de color en Bambu Studio a z = cart_e
    union() {
        linear_extrude(cart_e) letrero_contorno2d();
        translate([0,0,cart_e]) linear_extrude(1) intersection() { relieve2d(); offset(delta=-0.2) letrero_contorno2d(); }
    }
}
module cartel_base() {   // impreso tal cual (base sobre la cama)
    difference() {
        union() {
            base_deco(l=16, w=16, h=3, dx=0);
            translate([0,-4,0]) cube([cart_x+4, 8, 3]);                              // viga hacia afuera
            translate([cart_x-5, -post_y-6, 0]) hull() { cube([10, 2*post_y+12, 3]); translate([2,0,0]) cube([6, 2*post_y+12, 6]); }
        }
        for (s=[-1,1]) translate([cart_x-(cart_e+0.4)/2, s*post_y-(post_w+0.4)/2, 2]) cube([cart_e+0.4, post_w+0.4, 10]);  // ranuras de los postes
        translate([0,0,-10]) cube([500,500,20], center=true);
    }
}
module cartel_montado() {   // para ver: letrero vertical sobre su base
    color([0.15,0.35,0.2]) cartel_base();
    color([0.15,0.35,0.2]) translate([cart_x-cart_e/2, 0, 6]) rotate([90,0,90]) cartel_letrero();
}

// ================= PUENTE DE CELOSÍA (una pieza, un color) =================
// Abraza un segmento B: barandas por fuera de las dos bandas, unidas por vigas
// por DEBAJO del piso (no toca la vía). Queda trabado: no sube (vigas abajo) ni se corre
// hacia los lados (barandas). Se monta deslizando el segmento B dentro del puente antes
// de poner el B en el anillo.
pu_h     = 28;     // alto de la baranda sobre la cima de las bandas
pu_e     = 3;      // espesor de las barandas
pu_holg  = 0.5;
pu_bajo  = 4;      // espesor de las vigas bajo el piso
pu_n     = 8;      // paños de celosía
module baranda(r, signo) {   // signo +1 exterior, -1 interior; r = cara interior de la baranda
    a1 = -paso/2+0.6; a2 = paso/2-0.6; da = (a2-a1)/pu_n;
    zt = piso+labio+pu_h;
    ra = signo>0 ? r : r-pu_e;
    // cordón inferior (desde bajo el piso) y superior
    rotate(a1) rotate_extrude(angle=a2-a1, $fn=300) translate([ra, -pu_bajo]) square([pu_e, pu_bajo+piso+labio+3]);
    rotate(a1) rotate_extrude(angle=a2-a1, $fn=300) translate([ra, zt-3]) square([pu_e, 3]);
    rotate(a1) rotate_extrude(angle=a2-a1, $fn=300) translate([ra+(signo>0?0:-1), zt]) square([pu_e+1, 1.2]);  // pasamanos
    // montantes
    for (i=[0:pu_n]) rotate(a1+i*da) translate([ra, -1.5, 0]) cube([pu_e, 3, zt]);
    // diagonales en V (≥45°: sin soportes)
    for (i=[0:pu_n-1]) for (k=[0,1]) hull() {
        rotate(a1+(i+k)*da) translate([ra, 0, piso+labio+3]) cube([pu_e, 2.2, 0.1]);
        rotate(a1+(i+0.5)*da) translate([ra, 0, zt-3]) cube([pu_e, 2.2, 0.1]);
    }
    // postes de portal en los extremos, con remate
    for (a=[a1, a2]) rotate(a) translate([ra-1, 0, 0]) {
        translate([0,-3,0]) cube([pu_e+2, 6, zt+5]);
        translate([(pu_e+2)/2, 0, zt+5]) sphere(3.2);
    }
    // remaches decorativos en el cordón inferior
    for (i=[0:pu_n-1]) rotate(a1+(i+0.5)*da) translate([signo>0 ? ra+pu_e : ra, 0, piso+labio-1]) sphere(1.1, $fn=12);
}
module puente() {
    ri = r_in-blk-pu_holg; ro = r_out+blk+pu_holg;
    difference() {
        union() {
            baranda(ro, 1);
            baranda(ri, -1);
            // vigas transversales bajo el piso (se ven como el tablero del puente)
            for (i=[0:pu_n]) rotate(-paso/2+0.6+i*(paso-1.2)/pu_n) translate([ri-pu_e, -2, -pu_bajo]) cube([ro-ri+2*pu_e, 4, pu_bajo]);
            rotate(-paso/2+0.6) rotate_extrude(angle=paso-1.2, $fn=300) for (rr=[ri+8, ro-8]) translate([rr-1.5, -pu_bajo]) square([3, pu_bajo]); // largueros
        }
        // juego alrededor del segmento B (incluye montoncitos de nieve)
        minkowski_seguro();
    }
}
module minkowski_seguro() {   // volumen del segmento B + holgura, sin minkowski (rápido)
    rotate(-paso/2-1) rotate_extrude(angle=paso+2, $fn=300)
        offset(delta=pu_holg) union() { perfil_anillo2d(); }
    nb = floor(paso/nieve_paso);
    for (i=[0:nb-1]) if (len(search(i, enchufe_idx))==0) rotate(-paso/2+(i+0.5)*paso/nb)
        translate([r_out+blk/2-1, 0, piso+labio-0.6]) scale([1, 1.25, 0.55]) sphere(r=blk/2+0.5, $fn=24);
}

if (parte=="none") {
    if (pieza=="puente") rotate(-90) translate([-R,0,pu_bajo]) puente();
    if (pieza=="puente_montado") { color("white") seg_b(); color([0.6,0.1,0.08]) puente(); }
    if (pieza=="mono_nieve") mono_nieve();
    else if (pieza=="cartel_letrero") cartel_letrero();
    else if (pieza=="cartel_base") cartel_base();
    else if (pieza=="cartel_montado") cartel_montado();
}
