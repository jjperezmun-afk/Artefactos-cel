// =====================================================================
//  Familia en el vagón: Juan José, Loreto, Benjamín (poodle) y Federico (terrier).
//  Vagón hueco, interior 96 x 23 mm, pared 18 mm. Figuras sentadas, mirando hacia adelante (+X).
//  Estilo "chibi" (cabezas grandes) para que se lean a esta escala. Un color; se pintan a mano.
//    pieza = "base"     → inserto a presión para el vagón (con tarimas para los perros)
//    pieza = "juanjo" | "loreto" | "benjamin" | "federico" → cada figura, con espiga abajo
//    pieza = "vista"    → conjunto pintado dentro de un vagón de referencia
//  estilo = 1 gorros de Santa · 2 gorros de lana + bufandas · 3 mezcla (Santa, cintillo de reno, duende)
//  estilo = 4 (ELEGIDO) todos con gorro de Santa; perros = modelos del usuario adaptados (gen/gen_perros.py)
// =====================================================================
pieza  = "vista";
estilo = 4;
cortar_pared = false;       // en la vista: quita la pared lateral del vagón para ver el interior

vag_l = 96; vag_a = 23; vag_h = 18;   // interior del vagón
holg  = 0.3;                          // juego por lado del inserto
base_e = 3;                           // espesor de la placa
tarima = 5;                           // alto de las tarimas (perros y, en el estilo 4, también personas)
esp = 4; esp_l = 2.5; esp_j = 0.2;    // espiga cuadrada (en la base) y juego del hueco de cada figura
pos = [-38, -16, 8, 35.5];             // X de cada figura: Juanjo atrás, Loreto, Benjamín, Federico adelante
$fn = 28;

// colores de la vista (lo que se pintaría)
piel = [0.96,0.80,0.68]; c_pelo_j = [0.30,0.19,0.12]; c_pelo_l = [0.45,0.30,0.18];
rojo = [0.80,0.10,0.12]; blanco = [0.97,0.97,0.95]; verde = [0.10,0.45,0.22];
gris = [0.35,0.37,0.40]; negro = [0.08,0.08,0.08]; crema = [0.96,0.94,0.88]; azul = [0.15,0.30,0.70];
dorado = [0.90,0.72,0.20]; cafe = [0.45,0.28,0.15];
module c(col) { if (pieza=="vista") color(col) children(); else children(); }

// ---------- piezas comunes ----------
module plano_abajo() { intersection() { children(); translate([-60,-60,0]) cube([120,120,120]); } }
module hueco_espiga() { translate([-(esp/2+esp_j), -(esp/2+esp_j), -0.01]) cube([esp+2*esp_j, esp+2*esp_j, esp_l+0.3]); }
module espiga() { hull() { translate([-esp/2,-esp/2,0]) cube([esp, esp, esp_l-0.6]); translate([-esp/2+0.5,-esp/2+0.5,0]) cube([esp-1, esp-1, esp_l]); } }
module elip(p, r, s=[1,1,1]) { translate(p) scale(s) sphere(r=r); }
module tubo(p0, p1, r0, r1) { hull() { translate(p0) sphere(r=r0); translate(p1) sphere(r=r1); } }

module gorro_santa(hc, r, incl=-4) {   // hc = centro de la cabeza; incl = punta hacia atrás
    c(rojo) hull() { translate(hc+[0,0,r*0.45]) cylinder(r=r*1.03, h=1); translate(hc+[incl,0,r*1.75]) sphere(r=1.2); }
    c(blanco) translate(hc+[0,0,r*0.5]) rotate_extrude($fn=36) translate([r*1.0,0]) circle(r=1.5, $fn=14);
    c(blanco) translate(hc+[incl-0.8,0,r*1.8]) sphere(r=2.1);
}
module gorro_lana(hc, r, col=rojo) {
    c(col) intersection() { translate(hc) sphere(r=r*1.1); translate(hc+[-20,-20,r*0.25]) cube(40); }
    c(blanco) translate(hc+[0,0,r*0.25]) cylinder(r=r*1.07, h=2.2, $fn=36);
    c(blanco) translate(hc+[0,0,r*1.15]) sphere(r=2.3);
}
module gorro_duende(hc, r) {
    c(verde) hull() { translate(hc+[0,0,r*0.45]) cylinder(r=r*1.03, h=1); translate(hc+[-1,0,r*2.0]) sphere(r=0.9); }
    c(rojo) translate(hc+[0,0,r*0.5]) rotate_extrude($fn=36) translate([r*1.0,0]) circle(r=1.2, $fn=12);
    c(dorado) translate(hc+[-1,0,r*2.05]) sphere(r=1.5);
}
module cintillo_reno(hc, r) {
    c(cafe) intersection() { translate(hc) difference() { sphere(r=r*1.1); sphere(r=r*1.0); }
                             translate(hc+[-0.8,-20,0]) cube([1.6, 40, 20]); }
    for (s=[-1,1]) c(cafe) {
        a = hc+[0, s*r*0.55, r*0.85];
        tubo(a, a+[0, s*1.6, 4.2], 0.8, 0.7);
        tubo(a+[0, s*1.0, 2.6], a+[1.6, s*2.6, 3.6], 0.6, 0.55);
        tubo(a+[0, s*1.6, 4.2], a+[-1.3, s*2.4, 5.6], 0.6, 0.55);
    }
}
module bufanda(z, r, col=rojo) {
    c(col) translate([0,0,z]) rotate_extrude($fn=32) translate([r,0]) circle(r=1.5, $fn=12);
    c(col) hull() { translate([r*0.85, 1.8, z-0.5]) sphere(r=1.2); translate([r*0.95, 2.6, z-6]) scale([0.6,1,1]) sphere(r=1.4); }
}

// ---------- personas ----------
// hombre=true: Juanjo (pelo corto, barba corta). false: Loreto (pelo largo, raya al medio).
module persona(k, hombre) {
    s  = k;                          // factor de tamaño
    r  = 7.0*s;                      // radio de la cabeza
    hc = [0.5, 0, 31.5*s];           // centro de la cabeza
    col_pelo = hombre ? c_pelo_j : c_pelo_l;
    ropa = (estilo==2) ? (hombre ? verde : rojo) : (hombre ? gris : [0.55,0.58,0.62]);
    plano_abajo() translate([0,0,-1]) {
        // piernas sentadas y asiento macizo (quedan dentro del vagón)
        c(azul) translate([-6*s, -5.5*s, 0]) cube([15*s, 11*s, 3]);
        c(azul) for (y=[-1,1]) tubo([-3*s, y*3.8*s, 3.8], [8.5*s, y*3.8*s, 3.8], 3.6*s, 3.2*s);
        // torso y hombros
        c(ropa) hull() {
            elip([-1*s,0,6*s], 5.5*s, [1, 1.35, 0.8]);
            elip([0,0,17*s], 5.6*s, [0.95, 1.4, 0.9]);
            for (y=[-1,1]) translate([-0.8*s, y*6.2*s, 21.5*s]) sphere(r=2.8*s);
        }
        // brazos, manos sobre las rodillas
        for (y=[-1,1]) {
            c(ropa) tubo([-0.8*s, y*7.4*s, 20.5*s], [1.5*s, y*8.0*s, 11*s], 2.4*s, 2.2*s);
            c(ropa) tubo([1.5*s, y*8.0*s, 11*s], [7.5*s, y*5.0*s, 7.5*s], 2.2*s, 2.0*s);
            c(piel) translate([8.3*s, y*4.6*s, 7.4*s]) sphere(r=2.0*s);
        }
        // cuello y cabeza
        c(piel) translate([0.3,0,20*s]) cylinder(r=2.6*s, h=8*s);
        c(piel) translate(hc) scale([1,0.92,1.04]) sphere(r=r, $fn=40);
        c(piel) translate(hc+[r*0.95,0,-0.8*s]) sphere(r=1.3*s);                          // nariz
        c(piel) for (y=[-1,1]) translate(hc+[-0.3*s, y*r*0.9, -0.5*s]) scale([0.6,0.45,1]) sphere(r=1.8*s);  // orejas
        if (hombre) {
            // pelo corto: casquete con entradas, más alto arriba
            c(col_pelo) difference() {
                translate(hc+[-0.4*s,0,0.6*s]) scale([1.05,0.98,1.08]) sphere(r=r, $fn=40);
                translate(hc+[-30,-30,-30-0.4*s]) cube([60,60,30]);                     // bajo la sien
                translate(hc+[r*0.55,-30,-30+3.4*s]) cube([30,60,30]);                  // frente despejada
                translate(hc+[-r*0.35,-30,-30+0.4*s]) cube([r*0.9, 60, 30]);            // patilla/oreja libre
            }
            // barba corta (relieve fino) en la mandíbula
            c([0.55,0.42,0.35]) intersection() {
                translate(hc) scale([1.03,0.95,1.06]) sphere(r=r, $fn=40);
                translate(hc+[1.5*s,-30,-30-0.6*s]) cube([30,60,30]);
            }
        } else {
            // pelo largo: cae por detrás y a los lados hasta los hombros; raya al medio
            c(col_pelo) difference() {
                hull() {
                    translate(hc+[-0.3*s,0,0.3*s]) scale([1.06,1.02,1.1]) sphere(r=r, $fn=40);
                    translate([-3.2*s, 0, 19*s]) scale([0.45, 1.25, 0.25]) sphere(r=r);
                }
                translate(hc+[r*0.25,-r*0.78,-30+2.8*s]) cube([30, r*1.56, 30]);        // cara libre
                translate(hc+[r*0.62,-30,-30+5*s]) cube([30,60,30]);                    // flequillo corto al frente
                translate(hc+[-r, -0.35, r*0.85]) cube([r*1.6, 0.7, r]);                // raya al medio
            }
        }
        // navidad
        if (estilo==1) { gorro_santa(hc+[-0.3*s,0,0.6*s], r); bufanda(21*s, 3.6*s, hombre ? verde : rojo); }
        if (estilo==2) { gorro_lana(hc+[-0.3*s,0,0.5*s], r, hombre ? rojo : verde); bufanda(21*s, 3.6*s, hombre ? rojo : blanco); }
        if (estilo==3) { if (hombre) gorro_santa(hc+[-0.3*s,0,0.6*s], r); else cintillo_reno(hc+[-0.4*s,0,0.4*s], r); }
        if (estilo==4) { gorro_santa(hc+[-0.3*s,0,0.6*s], r); bufanda(21*s, 3.6*s, hombre ? verde : rojo); }
    }
}
module persona_pieza(k, hombre) { difference() { persona(k, hombre); hueco_espiga(); } }

// ---------- perros ----------
module rizos(centro, rad, n, rb) {   // bolitas repartidas sobre un casquete (esfera de Fibonacci)
    for (i=[0:n-1]) {
        zz = 1 - (i+0.5)/n*1.15; zz2 = max(-1, min(1, zz)); rr = sqrt(1-zz2*zz2); th = i*137.508;
        translate(centro + rad*[rr*cos(th), rr*sin(th), zz2]) sphere(r=rb, $fn=12);
    }
}
module benjamin() {   // poodle caniche blanco, sentado
    hc = [1.5, 0, 19];
    plano_abajo() translate([0,0,-0.6]) {
        c(blanco) hull() { elip([-2,0,5], 5, [1.1,1,1]); elip([1,0,12], 4.2); }
        c(blanco) rizos([1,0,12], 4.0, 26, 1.4);                                   // pecho rizado
        c(blanco) for (y=[-1,1]) tubo([4,y*2.2,7], [5,y*2.2,1.5], 1.5, 1.4);       // patas delanteras
        c(blanco) translate(hc) sphere(r=4.4);
        c(blanco) rizos(hc+[-0.5,0,0.6], 4.4, 34, 1.65);                           // copete
        c(blanco) hull() { translate(hc+[3,0,-1.6]) sphere(r=2.3); translate(hc+[5.6,0,-2.1]) sphere(r=1.8); }   // hocico
        c(negro) translate(hc+[7.2,0,-1.7]) sphere(r=1.0);                          // nariz
        c(blanco) for (y=[-1,1]) for (j=[0:3]) translate(hc+[-0.2, y*(4.2+0.15*j), -1.4-1.8*j]) sphere(r=1.75-0.1*j, $fn=12);   // orejas largas
        if (estilo==1) c(rojo) translate([0,0,15.3]) rotate_extrude($fn=24) translate([3.6,0]) circle(r=0.9,$fn=10);   // collar
        if (estilo!=2) c(dorado) translate([3.9,0,14.6]) sphere(r=1.3);             // cascabel
        if (estilo==2) c(rojo) hull() { translate([0,0,15]) rotate_extrude($fn=24) translate([3.5,0]) circle(r=0.9,$fn=10); translate([4.4,0,12.4]) sphere(r=1); }  // pañuelo
        if (estilo==1) cintillo_reno(hc+[-0.6,0,1.2], 4.6);
        if (estilo==2) gorro_lana(hc+[-0.6,0,1.4], 4.4, verde);
        if (estilo==3) gorro_duende(hc+[-0.6,0,1.4], 4.4);
    }
}
module federico() {   // quiltro tipo parson russell: blanco, orejas y ojo derecho negros, barbita
    hc = [1, 0, 19];
    plano_abajo() translate([0,0,-0.6]) {
        c(blanco) hull() { elip([-2,0,5], 4.6, [1.15,1,1]); elip([1.4,0,12], 3.8); }
        c(blanco) for (y=[-1,1]) tubo([3.6,y*2,7], [4.6,y*2,1.4], 1.3, 1.2);
        c(blanco) translate(hc) scale([1.1,0.95,0.92]) sphere(r=4);
        c(blanco) hull() { translate(hc+[3,0,-0.8]) sphere(r=2.4); translate(hc+[6.4,0,-1.6]) sphere(r=1.9); }   // hocico
        c(blanco) hull() { translate(hc+[5.2,0,-3.4]) sphere(r=1.3); translate(hc+[6.6,0,-3.8]) sphere(r=1.0); }  // barbita
        c(negro) translate(hc+[8.1,0,-1.2]) sphere(r=1.1);                          // nariz
        c(blanco) for (y=[-1,1]) translate(hc+[3.4, y*1.9, 1.6]) sphere(r=0.9, $fn=12);   // cejas
        c(negro) translate(hc+[2.9,-2.05,0.4]) scale([0.5,0.9,0.9]) sphere(r=1.8, $fn=16); // mancha ojo derecho (vista)
        c(negro) for (y=[-1,1]) hull() {                                          // orejas caídas
            translate(hc+[0.4, y*3.4, 2.4]) scale([1,0.4,1]) sphere(r=1.6, $fn=12);
            translate(hc+[2.0, y*4.4, -1.2]) scale([1,0.35,1]) sphere(r=1.5, $fn=12);
        }
        // arnés "POLICE K9" (pintar la palabra)
        c(negro) intersection() { hull() { elip([-2,0,5], 4.6*1.09, [1.15,1,1]); elip([1.4,0,12], 3.8*1.1); } translate([-20,-20,8.5]) cube([40,40,3.2]); }
        c(negro) translate([-1.6,0,11.3]) rotate([90,0,0]) rotate_extrude(angle=180, $fn=20) translate([2.2,0]) circle(r=0.7,$fn=10);   // asa
        if (estilo==1) gorro_santa(hc+[-0.6,0,0.8], 4.3, -2.5);
        if (estilo==2) c(verde) translate([0,0,14.6]) rotate_extrude($fn=24) translate([3.2,0]) circle(r=0.8,$fn=10);
        if (estilo==3) gorro_santa(hc+[-0.6,0,0.8], 4.3, -2.5);
    }
}

// ---------- base a presión ----------
// placas ovaladas bajo los perros (deben coincidir con gen/gen_perros.py): semiejes x, y
placa_ben = [9.0, 5.7]; placa_fed = [8.4, 7.0];
bl = vag_l - 2*holg; ba = vag_a - 2*holg;
module tarima_oval(se) { scale([se[0]+0.8, se[1]+0.8, 1]) cylinder(r=1, h=base_e+tarima, $fn=64); }
module base() {
    difference() {
        union() {
            translate([0,0,base_e/2]) linear_extrude(base_e, center=true) offset(r=1.5) square([bl-3, ba-3], center=true);
            if (estilo==4) for (i=[0,1]) translate([pos[i], 0, 0]) linear_extrude(base_e+tarima) offset(r=1.5) translate([-5.5+1.5, -6+1.5]) square([16-3, 12-3]);
            translate([pos[2], 0, 0]) tarima_oval(placa_ben);
            translate([pos[3], 0, 0]) tarima_oval(placa_fed);
        }
        translate([0,0,-0.01]) linear_extrude(0.6) mirror([1,0,0]) text("2026", size=6, halign="center", valign="center");
    }
    for (i=[0:3]) translate([pos[i], 0, (i<2 && estilo!=4) ? base_e : base_e+tarima]) espiga();
}
module perro_stl(n) { import(str("stl/familia_", n, ".stl")); }
module figuras() {
    if (estilo==4) {   // figuras detalladas (gen/gen_personas.py) y perros adaptados (gen/gen_perros.py)
        translate([pos[0],0,base_e+tarima]) c([0.93,0.80,0.70]) import("stl/familia_juanjo.stl");
        translate([pos[1],0,base_e+tarima]) c([0.93,0.80,0.70]) import("stl/familia_loreto.stl");
        translate([pos[2],0,base_e+tarima]) c(blanco) perro_stl("benjamin");
        translate([pos[3],0,base_e+tarima]) c(blanco) perro_stl("federico");
    } else {
        translate([pos[0],0,base_e]) persona(1.0, true);
        translate([pos[1],0,base_e]) persona(0.92, false);
        translate([pos[2],0,base_e+tarima]) benjamin();
        translate([pos[3],0,base_e+tarima]) federico();
    }
}

if (pieza=="base") base();
// (estilo 1-3) figuras simples; las detalladas salen de gen/gen_personas.py
else if (pieza=="juanjo_simple") persona_pieza(1.0, true);
else if (pieza=="loreto_simple") persona_pieza(0.92, false);
else if (pieza=="vista") {
    color([0.85,0.85,0.82]) base();
    figuras();
    // vagón de referencia
    color([0.70,0.12,0.12]) difference() {
        translate([-vag_l/2-2, -vag_a/2-2, -4]) cube([vag_l+4, vag_a+4, vag_h+4]);
        translate([-vag_l/2, -vag_a/2, 0]) cube([vag_l, vag_a, 50]);
        if (cortar_pared) translate([-vag_l, -vag_a/2-5, 0]) cube([2*vag_l, 5.1, 50]);
    }
}
