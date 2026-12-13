// =====================================================================
//  Cabaña alpina — "túnel" navideño para el anillo v2 (R = 325)
//  Dos piezas para imprimir en distinto color:
//    pieza = "muros"  → muros + base (se imprime parada, base en la cama)
//    pieza = "techo"  → techo + chimenea (se imprime como va puesto, aleros en la cama)
//    pieza = "vista"  → montaje de referencia sobre el anillo
//  Se fija al anillo con 2 pines sueltos (pin.stl) en los enchufes de un segmento.
//  Va centrada en cualquier segmento (A o B): sus enchufes quedan a ±6,7° del centro.
// =====================================================================
include <deco_base.scad>
deco  = "ninguna";
parte = "none";
pieza = "vista";

zb   = piso + labio;          // cima de las bandas (la cabaña se apoya ahí)
W    = 90;                    // ancho (radial)
L    = 100;                   // largo (a lo largo de la vía)
t    = 4;                     // espesor de muros
Hw   = 60;                    // alto de los muros laterales (desde la cima de las bandas)
ang  = 52;                    // pendiente del techo
Hp   = Hw + (W/2)*tan(ang);   // cumbrera (cara de abajo del techo)
base_h  = 5;                  // zócalo que se apoya sobre las bandas
hueco   = 18.5;               // medio ancho libre sobre la vía, a la altura del zócalo
puerta_w = 58;                // puerta (ambos frentes): ancho
puerta_h = 92;                //   alto libre sobre la cima de las bandas
ven_w = 38; ven_h = 30; ven_z = 22;   // ventana grande, solo en el muro EXTERIOR
dx   = -2;                    // corre la casa hacia el tronco: centra la curva de la vía en las puertas
vuelo_l = 7;                  // alero en los frentes
vuelo_s = 8;                  // alero en los lados (horizontal)
e_techo = 4;                  // espesor del techo
holg    = 0.4;                // juego techo–muros
$fn = 64;

// ---------- utilidades ----------
module perfil_casa2d(w=W) { polygon([[-w/2,0],[w/2,0],[w/2,Hw],[0,Hw+(w/2)*tan(ang)],[-w/2,Hw]]); }
module puerta2d() {           // arco con remate a 45° recortado en la clave: puente corto, sin soportes
    r = puerta_w/2;
    translate([-r, base_h]) square([puerta_w, puerta_h - r - base_h]);
    translate([0, puerta_h-r]) intersection() { hull() { circle(r); rotate(45) square(r); } translate([-r,-r]) square([2*r, 2*r]); }
}
module ranura_v(lado) { rotate([45,0,0]) cube([lado, 1.2, 1.2], center=true); }

// ---------- MUROS ----------
module muros_local() {
    difference() {
        union() {
            difference() {   // casa hueca con muros de frente
                rotate([90,0,0]) translate([0,0,-L/2]) linear_extrude(L) perfil_casa2d();
                translate([-(W/2-t), -(L/2-t), t]) cube([W-2*t, L-2*t, 300]);   // abierta arriba: el techo es otra pieza
                // troncos: ranuras en V (laterales y frentes, bajo el alero)
                for (z=[base_h+7 : 8 : Hw-3]) {
                    for (sx=[-1,1]) translate([sx*W/2, 0, z]) rotate([0,0,90]) ranura_v(L+2);
                    for (sy=[-1,1]) translate([0, sy*L/2, z]) ranura_v(W+2);
                }
            }
            translate([-W/2, -L/2, 0]) cube([W, L, base_h]);   // zócalo (apoya en las bandas)
            // marco de puerta en relieve
            for (s=[-1,1]) translate([0, s*(L/2), 0]) rotate([90,0,0]) linear_extrude(3, center=true)
                difference() { offset(delta=4) puerta2d(); offset(delta=0.01) union() { puerta2d(); translate([-puerta_w/2, -10]) square([puerta_w, base_h+12]); } translate([-60,-10]) square([120, base_h+10]); }
            // corona en relieve sobre cada puerta
            for (s=[-1,1]) translate([0, s*(L/2+1), puerta_h+12.5]) rotate([90,0,0]) linear_extrude(2, center=true)
                difference() { circle(7, $fn=40); circle(4, $fn=30); }
            // marco y alféizar de la ventana (muro exterior, +X)
            translate([W/2, 0, ven_z + ven_h/2]) {
                cube([3, ven_w+8, ven_h+8], center=true);
                hull() {   // alféizar con chaflán abajo
                    translate([0, -(ven_w+12)/2, -ven_h/2-7]) cube([4.5, ven_w+12, 3]);
                    translate([0, -(ven_w+12)/2, -ven_h/2-10]) cube([0.1, ven_w+12, 3]);
                }
            }
        }
        for (s=[-1,1]) translate([0, s*L/2, 0]) rotate([90,0,0]) linear_extrude(4*t, center=true) puerta2d();   // puertas
        translate([W/2, 0, ven_z + ven_h/2]) cube([20, ven_w, ven_h], center=true);   // ventana pasante
    }
}

// ---------- TECHO ----------
function z_techo(x) = Hw + (W/2 - abs(x))*tan(ang);   // cara inferior del techo (= borde de los frentes)
z_alero = Hw - vuelo_s*tan(ang);
module techo2d() {   // aleros cortados en horizontal: apoyan planos en la cama
    xe = W/2 + vuelo_s; dz = e_techo/cos(ang); xt = xe + dz/tan(ang);
    polygon([[-xt, z_alero], [-xe, z_alero], [0, Hp], [xe, z_alero], [xt, z_alero], [0, Hp+dz]]);
}
module techo_local() {
    xc = W*0.22; yc = L*0.2; cl = 14;
    difference() {
        union() {
            rotate([90,0,0]) translate([0,0,-L/2-vuelo_l]) linear_extrude(L+2*vuelo_l) techo2d();
            // nieve en la cumbrera
            translate([0,0,Hp+e_techo/cos(ang)-1.5]) rotate([90,0,0]) scale([1.3,1,1]) cylinder(r=3.2, h=L+2*vuelo_l, center=true);
            // chimenea (lado exterior) con nieve arriba
            intersection() {
                translate([xc-cl/2, yc-cl/2, 0]) cube([cl, cl, Hp+14]);
                rotate([90,0,0]) translate([0,0,-L]) linear_extrude(2*L) polygon([[-W/2-vuelo_s,z_alero],[0,Hp],[W/2+vuelo_s,z_alero],[W/2+vuelo_s,300],[-W/2-vuelo_s,300]]);
            }
            translate([xc, yc, Hp+14]) hull() { translate([0,0,1.5]) cube([cl+3, cl+3, 3], center=true); cube([cl, cl, 0.1], center=true); }
            translate([xc, yc, Hp+17]) scale([1,1,0.45]) sphere(r=(cl+2)/2*1.2);
            // costillas en V justo por dentro de cada frente: centran el techo y no lo dejan deslizar
            for (s=[-1,1]) translate([0, s*(L/2 - t - holg - 1.5), 0]) rotate([90,0,0]) linear_extrude(3, center=true)
                intersection() {
                    polygon([[-W/2,z_techo(W/2)],[0,Hp],[W/2,z_techo(W/2)],[W/2,z_techo(W/2)-7],[0,Hp-7],[-W/2,z_techo(W/2)-7]]);
                    translate([-(W/2-t-holg), 0]) square([W-2*t-2*holg, 300]);
                }
        }
        translate([0,0,-1]) cube([400,400,2*(z_alero+1)], center=true);   // nada bajo el alero (cama)
    }
}

// ---------- montaje en el anillo ----------
module en_anillo() { translate([R+dx, 0, zb]) children(); }
module negativo_anillo() {   // montoncitos de nieve de 3 segmentos + enchufes pasantes
    nb = floor(paso/nieve_paso);
    for (k=[-1:1]) for (i=[0:nb-1]) if (len(search(i, enchufe_idx))==0)
        rotate(k*paso - paso/2 + (i+0.5)*paso/nb)
            translate([r_out+blk/2-1, 0, zb-0.6]) scale([1, 1.25, 0.55]) sphere(r=blk/2+0.4, $fn=24);
    for (a=ang_enchufes()) rotate(a) translate([r_out+blk/2-1, 0, zb-0.01])
        translate([-(pin_lado/2+enchufe_holg), -(pin_lado/2+enchufe_holg), 0]) cube([pin_lado+2*enchufe_holg, pin_lado+2*enchufe_holg, 30]);
    // paso libre del tren sobre la vía (sigue la curva)
    rotate(-20) rotate_extrude(angle=40, $fn=720) translate([R-hueco, zb-1]) square([2*hueco, base_h+2]);
}
module muros() { difference() { en_anillo() muros_local(); negativo_anillo(); } }
module techo() { en_anillo() techo_local(); }

if (pieza=="muros") translate([-(R+dx), 0, -zb]) muros();
else if (pieza=="techo") translate([-(R+dx), 0, -zb-z_alero]) techo();
else if (pieza=="vista") {
    color([0.95,0.95,0.93]) for (k=[-1:1]) rotate(k*paso) seg_b();
    color([0.15,0.15,0.15]) translate([0,0,piso]) rotate(-25) rotate_extrude(angle=50, $fn=400) for (d=[-10,10]) translate([R+d-1,0]) square([2,3]);
    color([0.5,0.29,0.14]) muros();
    color([0.6,0.12,0.12]) techo();
}
