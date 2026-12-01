// Bocetos de ideas de decoración (solo visualización)
include <deco_base.scad>
deco = "ninguna";
idea = "estacion";
$fn = 32;
module tramo() {
    color("white") { seg_b(); rotate(paso) seg_a(); rotate(-paso) seg_a(); }
    color([0.15,0.15,0.15]) translate([0,0,piso]) rotate(-1.5*paso) rotate_extrude(angle=paso*3,$fn=300) translate([R-via_ancho/2,0]) square([via_ancho,2.5]);
}
module tren(a0=-20) for (k=[0:1]) rotate(a0+k*13) translate([R,0,piso+3]) rotate(90) {
    color(k==0?[0.1,0.1,0.1]:[0.7,0.1,0.1]) translate([-36,-16,6]) cube([72,32,42]);
    if (k==0) color([0.1,0.1,0.1]) translate([20,0,48]) cylinder(d=12,h=14); }
// coloca en un enchufe; +X local = hacia afuera
module en(k) { rotate(ang_enchufes()[k]) translate([r_out+blk/2-1,0,piso+labio]) children(); }
module en_a(a) { rotate(a) translate([r_out+blk/2-1,0,piso+labio]) children(); }

module estacion() {
    color([0.85,0.85,0.85]) translate([2,-60,0]) cube([50,120,5]);                       // andén
    color([0.55,0.12,0.1]) translate([22,-40,5]) cube([28,80,38]);                        // edificio
    color([0.25,0.25,0.3]) translate([20,-44,43]) rotate([90,0,0]) translate([0,0,-88]) linear_extrude(88) polygon([[-4,0],[36,0],[16,20]]); // techo
    color([1,0.85,0.4]) for (y=[-30,-10,10]) translate([21.5,y,18]) cube([1,10,14]);     // ventanas
    color([0.3,0.2,0.1]) translate([21.5,22,5]) cube([1,10,24]);                           // puerta
    color("white") translate([21,-12,32]) rotate([0,90,0]) cylinder(d=12,h=1);           // reloj
    color([0.4,0.25,0.12]) translate([8,-50,5]) { cube([8,22,3]); for (y=[0,19]) translate([0,y,-0]) cube([8,3,6]); translate([6,0,3]) cube([2,22,8]); } // banca
    color([0.1,0.1,0.1]) for (y=[-55,55]) translate([6,y,5]) { cylinder(d=2.5,h=50); translate([0,0,50]) color([1,0.9,0.5]) sphere(4); }
}
module cruce() {
    color("white") translate([4,0,0]) cylinder(d=5,h=55);
    for (r=[40,-40]) color("white") translate([4,0,50]) rotate([r,0,0]) translate([-1,-16,-3]) cube([2,32,6]);
    for (r=[40,-40]) color("red") translate([3.8,0,50]) rotate([r,0,0]) for (y=[-12,0,12]) translate([-1,y-3,-3.1]) cube([2.2,4,6.2]);
    color([0.1,0.1,0.1]) translate([4,0,30]) rotate([0,90,0]) for (y=[-6,6]) translate([0,y,0]) { cylinder(d=8,h=6,center=true); color("red") translate([0,0,-4]) cylinder(d=6,h=1); }
    // barrera (levantada en ángulo)
    color("white") translate([16,0,0]) cube([8,8,18],center=false);
    for (i=[0:5]) color(i%2?"white":"red") translate([20,4,16]) rotate([0,-70,0]) translate([i*10,-1.5,0]) cube([10,3,3]);
}
module casa(c=[0.6,0.15,0.1], h=30, w=36, l=40) {
    color(c) translate([-l/2,-w/2,0]) cube([l,w,h]);
    color("white") translate([-l/2-3,0,h]) rotate([90,0,90]) linear_extrude(l+6) polygon([[-w/2-4,0],[w/2+4,0],[0,w*0.55]]);
    color([1,0.85,0.4]) for (y=[-8,8]) translate([-l/2-0.5,y-4,h*0.4]) cube([1,8,9]);
    color([0.5,0.5,0.5]) translate([l/4,w/5,h]) cube([6,6,w*0.45]);
}
module iglesia() {
    casa([0.9,0.88,0.8], 30, 32, 44);
    color([0.9,0.88,0.8]) translate([-30,-9,0]) cube([18,18,58]);
    color([0.25,0.25,0.3]) translate([-21,0,58]) cylinder(r1=14,r2=0,h=26,$fn=4);
    color([0.85,0.7,0.2]) translate([-21,0,84]) { cylinder(d=2,h=10); translate([0,0,6]) cube([1,7,2],center=true); }
}
module mono_nieve() {
    color("white") { sphere(11); translate([0,0,15]) sphere(8); translate([0,0,26]) sphere(6); }
    color([0.1,0.1,0.1]) translate([0,0,31]) { cylinder(r=7,h=1.5); cylinder(r=4.5,h=9); }
    color("orange") translate([-5,0,26]) rotate([0,-90,0]) cylinder(r1=1.3,r2=0,h=6);
    color("red") translate([0,0,20.5]) rotate_extrude() translate([6,0]) circle(1.6);
}
module trineo() {
    color([0.7,0.1,0.1]) hull() { translate([-14,-9,6]) cube([28,18,4]); translate([-12,-9,10]) cube([10,18,14]); }
    color([0.8,0.65,0.2]) for (y=[-10,10]) translate([-16,y-1,0]) { cube([34,2,2]); translate([30,0,0]) rotate([0,-50,0]) cube([8,2,2]); }
    color([0.75,0.1,0.1]) translate([-4,0,12]) { cylinder(r=6,h=14); translate([0,0,17]) color([1,0.85,0.75]) sphere(4.5); translate([0,0,20]) color("red") cylinder(r1=4.5,r2=0,h=8); }
    color([0.4,0.25,0.12]) translate([28,0,0]) { translate([-6,-4,10]) cube([16,8,9]); for (x=[-5,7]) for (y=[-3,3]) translate([x,y,0]) cylinder(d=2.5,h=11); translate([10,0,16]) rotate([0,30,0]) cylinder(d=5,h=10); translate([14,0,25]) sphere(4); color("red") translate([18,0,25]) sphere(1.5); }
}
module cartel(txt="NAVIDAD 2026") {
    color([0.1,0.1,0.1]) for (y=[-40,40]) translate([6,y,0]) cylinder(d=4,h=48);
    color([0.12,0.25,0.15]) translate([4,-46,30]) cube([4,92,18]);
    color("white") translate([8.2,0,39]) rotate([90,0,90]) linear_extrude(1) text(txt, size=7, halign="center", valign="center", font="DejaVu Sans:style=Bold");
    color([0.85,0.7,0.2]) translate([4,-48,48]) cube([4,96,2]);
}
module puente() {   // barandas de celosía a ambos lados de un segmento
    for (lado=[-1,1]) rotate(-paso/2) {
        rr = lado>0 ? r_out+blk/2-1 : r_in-blk/2;
        n = 10; da = paso/n;
        color([0.25,0.3,0.4]) {
            for (i=[0:n]) rotate(i*da) translate([rr,0,piso+labio]) cylinder(d=3,h=26,$fn=8);
            for (z=[2,26]) translate([0,0,piso+labio+z]) rotate_extrude(angle=paso,$fn=200) translate([rr-1.5,-1.5]) square([3,3]);
            for (i=[0:n-1]) hull() { rotate(i*da) translate([rr,0,piso+labio+2]) sphere(1.2,$fn=8); rotate((i+1)*da) translate([rr,0,piso+labio+26]) sphere(1.2,$fn=8); }
        }
    }
}
tramo();
if (idea=="estacion") { tren(-30); en_a(0) estacion(); }
if (idea=="cruce") { tren(-30); en(1) cruce(); }
if (idea=="pueblo") { tren(-32); en_a(-8) translate([30,0,0]) casa(); en_a(4) translate([28,0,0]) iglesia(); en_a(16) translate([26,0,0]) casa([0.2,0.35,0.5],26,30,34); }
if (idea=="personajes") { tren(-30); en(0) translate([18,0,11]) mono_nieve(); en(1) translate([26,0,0]) rotate(-90) trineo(); }
if (idea=="cartel") { tren(-30); en_a(0) cartel(); }
if (idea=="puente") { tren(-12); puente(); }
