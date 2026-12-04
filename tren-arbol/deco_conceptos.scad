// Conceptos de decoración (solo visualización, aún no imprimibles)
include <tren_arbol.scad>
opcion = "anillo";
z0 = 0;
module tramo(a=40) { color("white") for (i=[-1:1]) rotate(i*paso) if (i==0) seg_a(); else seg_b();
    color([0.15,0.15,0.15]) translate([0,0,piso]) rotate(-paso*1.5) rotate_extrude(angle=paso*3,$fn=200) translate([R-via_ancho/2,0]) square([via_ancho,2.5]); }
module tren() { for (k=[0:2]) rotate(-14+k*14) translate([R,0,piso+3]) rotate(90) {
    color(k==0?[0.1,0.1,0.1]:[0.7,0.1,0.1]) translate([-38,-17,6]) cube([76,34,40]);
    color("black") for (x=[-25,25]) translate([x,0,0]) rotate([90,0,0]) cylinder(d=12,h=34,center=true);
    if (k==0) color([0.1,0.1,0.1]) translate([20,0,46]) cylinder(d=12,h=20); } }
// 1. ESTACIÓN NEVADA en el borde exterior
module estacion() {
    rotate(0) translate([r_out+blk, 0, 0]) {
        color("white") translate([0,-55,0]) cube([45,110,8]);                     // andén
        color([0.55,0.1,0.1]) translate([12,-35,8]) cube([30,70,40]);              // casita
        color("white") translate([10,-40,48]) rotate([90,0,0]) translate([0,0,-80]) linear_extrude(80) polygon([[0,0],[34,0],[17,18]]); // techo nevado
        color([0.95,0.85,0.4]) for (y=[-20,5]) translate([11,y,22]) cube([2,12,14]); // ventanas
        color([0.2,0.2,0.2]) for (y=[-50,50]) translate([6,y,8]) { cylinder(d=3,h=55); translate([0,0,55]) color([1,0.9,0.5]) sphere(5); } // faroles
    }
}
// 2. TÚNEL DE MONTAÑA NEVADA
module tunel() {
    difference() {
        hull() for (p=[[-12,0,55],[12,0,55],[0,35,60],[-5,55,35],[6,50,40]]) rotate(p[0]) translate([R+p[1]*0.3,0,p[1]*0.4]) scale([1,1.3,1]) sphere(p[2], $fn=40);
        translate([0,0,-200]) cylinder(r=2000,h=200);
        rotate(-40) rotate_extrude(angle=80,$fn=200) translate([R,0]) hull() { translate([-32,-1]) square([64,40]); translate([0,40]) scale([1,1.1]) circle(32); }
    }
}
// 3. CERCA + PINITOS + FAROLES a lo largo del borde
module cerca() {
    for (a=[-28:4:28]) rotate(a) translate([r_out+blk/2,0,piso+labio]) color([0.45,0.3,0.18]) cube([3,3,22],center=false);
    for (a=[-28:4:24]) for (zz=[8,16]) rotate(a) translate([r_out+blk/2,0,piso+labio+zz]) color([0.45,0.3,0.18]) rotate(2) cube([2.5,26,3]);
    for (a=[-18,6,22]) rotate(a) translate([r_out+blk+18,0,0]) { color("white") cylinder(r=14,h=4);
        color([0.1,0.35,0.15]) for (k=[0:2]) translate([0,0,6+k*14]) cylinder(r1=13-k*3.5,r2=3,h=20); color("white") translate([0,0,46]) sphere(3); }
}
if (opcion=="anillo") { tramo(); tren(); }
if (opcion=="estacion") { tramo(); tren(); estacion(); }
if (opcion=="tunel") { tramo(); rotate(-20) tren(); color("white") tunel(); }
if (opcion=="cerca") { tramo(); tren(); cerca(); }
