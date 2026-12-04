include <tren_arbol.scad>
mitad = "front";   // front (y<0) o back
module carro(a, L, W, H, c1, c2) {      // vagón a lo largo del arco en el ángulo a
    rotate(a) translate([R, 0, hub_h+piso+2]) rotate(90) {
        color(c1) translate([-L/2,-W/2,8]) cube([L,W,H-8]);
        color("black") translate([-L/2+5,-W/2+3,0]) cube([L-10,W-6,8]);
        color(c2) translate([-L/2-2,-W/2-2,H]) cube([L+4,W+4,5]);
    }
}
module escena() {
    color("white") { buje_a(); buje_b();
        for (i=[0:n_brazos-1]) rotate(i*360/n_brazos) { translate([0,0,hub_piso]) brazo(); translate([0,0,hub_h]) seg_a(); rotate(paso) translate([0,0,hub_h]) seg_b(); } }
    color([0.15,0.15,0.15]) translate([0,0,hub_h+piso]) difference(){cylinder(r=R+via_ancho/2,h=2.5,$fn=240); translate([0,0,-1]) cylinder(r=R-via_ancho/2,h=5,$fn=240);}
    // tren (aprox.): loco, ténder, coche de pasajeros, carro de carga
    carro(-90, 150, 38, 55, [0.1,0.1,0.1], [0.6,0.05,0.05]);
    rotate(-90) translate([R, 0, hub_h+piso+2]) rotate(90) color([0.12,0.12,0.12]) {
        translate([40,0,55]) cylinder(d=14,h=28); translate([10,0,55]) cylinder(d=10,h=14);
        translate([70,0,30]) rotate([0,90,0]) cylinder(d=36,h=6); }
    carro(-90+27, 85, 38, 45, [0.1,0.1,0.1], [0.2,0.2,0.2]);
    carro(-90+53, 120, 38, 48, [0.75,0.1,0.1], [0.75,0.75,0.75]);
    carro(-90+80, 110, 38, 45, [0.55,0.05,0.05], [0.45,0.05,0.05]);
}
intersection() { escena(); translate([-1000, mitad=="front" ? -1015 : -15, -500]) cube([2000,1000,1000]); }
