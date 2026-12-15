// Sistema modular de decoraciones para el tren del árbol.
// El anillo tiene 24 enchufes cuadrados en la banda exterior.
// Cada decoración tiene un enchufe igual en su base, y se unen con un
// PIN suelto (pin.stl) que se imprime acostado para que sea resistente.
include <tren_arbol.scad>

pin_total = 2*enchufe_prof - 0.6;   // largo del pin doble

// Pin suelto (imprimir acostado). Puntas achaflanadas para entrar fácil.
module pin() {
    c = 0.6;
    rotate([0,90,0]) translate([-pin_lado/2,-pin_lado/2,0]) hull() {
        translate([c,c,0]) cube([pin_lado-2*c, pin_lado-2*c, pin_total]);
        translate([0,0,c]) cube([pin_lado, pin_lado, pin_total-2*c]);
    }
}
// Restar esto de la base de cualquier decoración (centrado en el origen, z=0 = fondo)
module enchufe_deco() {
    translate([-(pin_lado/2+enchufe_holg), -(pin_lado/2+enchufe_holg), -1])
        cube([pin_lado+2*enchufe_holg, pin_lado+2*enchufe_holg, enchufe_prof+1]);
}
// REGLA para diseñar decoraciones: nada por encima de la banda puede quedar
// a menos de "libre_tren" mm del pin hacia la vía (eje -X local), o choca con el tren.
// En coordenadas locales del enchufe: +X = hacia afuera del árbol, -X = hacia la vía.
libre_tren = 3;
// Base estándar: placa redondeada con enchufe; la decoración se construye encima
module base_deco(l=26, w=16, h=4, dx=8) {   // dx: desplaza la placa hacia afuera
    difference() {
        translate([dx,0,0]) hull() { linear_extrude(h-1) offset(r=3) square([l-6, w-6], center=true);
                 linear_extrude(h) offset(r=2) square([l-6, w-6], center=true); }
        enchufe_deco();
    }
}
// Ejemplo: pinito nevado
module pino() {
    base_deco();
    translate([12,0,0]) {   // tronco desplazado hacia afuera: no toca el tren
        color([0.1,0.35,0.15]) for (k=[0:3]) translate([0,0,4+k*9]) cylinder(r1=9-k*1.8, r2=1.5, h=14, $fn=8*(4-k)+8);
        translate([0,0,40]) sphere(2.2, $fn=24); }
}
deco = "pino";
if (parte=="none") { if (deco=="pino") pino(); else if (deco=="pin") pin(); }
