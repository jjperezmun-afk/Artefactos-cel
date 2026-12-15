// Conceptos de "casa-túnel" navideña (solo visualización). opcion = 1, 2 o 3
opcion = 1;
R = 325; rb_i = 294; rb_o = 356; zb = 10;   // anillo v2
W = 90;  L = 100;  Hw = 72;  t = 4;          // casa: ancho (radial), largo (en la vía), alto de muros, espesor
ang = 52;                                   // pendiente del techo (en punta)
Hp = Hw + (W/2+6)*tan(ang);                 // altura de la cumbrera
puerta_w = 54; puerta_h = 98;               // hueco libre para el tren (desde la base del anillo)
$fn = 48;

blanco = [0.96,0.96,0.94]; madera=[0.62,0.36,0.18]; techo=[0.55,0.12,0.12]; nieve=[1,1,1];
jengibre=[0.72,0.43,0.2]; glaseado=[1,0.98,0.95]; piedra=[0.85,0.84,0.8]; dorado=[0.95,0.75,0.2];

// ---------- anillo y vía ----------
module anillo() {
    color(blanco) translate([-R,0,0]) rotate(-14) rotate_extrude(angle=28, $fn=400) {
        translate([rb_i,0]) square([rb_o-rb_i, 7]);
        translate([rb_i,0]) square([12.5, zb]);
        translate([rb_o-12.5,0]) square([12.5, zb]);
    }
    color([0.15,0.15,0.15]) translate([-R,0,0]) rotate(-14) rotate_extrude(angle=28, $fn=400)
        for (d=[-10,10]) translate([R+d-1,7]) square([2,3.5]);
    color([0.2,0.2,0.2]) for (a=[-13.5:1.1:13.5]) translate([-R,0,0]) rotate(a) translate([R-15,-2,7]) cube([30,4,1.5]);
}

// ---------- piezas comunes ----------
module perfil_casa(w=W, hw=Hw) { polygon([[-w/2,0],[w/2,0],[w/2,hw],[0,hw+(w/2)*tan(ang)],[-w/2,hw]]); }
module cuerpo() {   // casa cerrada con muros de frente; la vía entra por las puertas de los frentes
    difference() {
        rotate([90,0,0]) translate([0,0,-L/2]) linear_extrude(L) perfil_casa();
        rotate([90,0,0]) translate([0,0,-L/2+t]) linear_extrude(L-2*t) offset(delta=-t) perfil_casa();
        translate([0,0,-1]) cube([W-2*t, L+2, 2], center=true);
    }
}
module techo2(vuelo=7, e=4) {   // dos aguas, con alero
    rotate([90,0,0]) translate([0,0,-L/2-vuelo]) linear_extrude(L+2*vuelo) difference() {
        offset(delta=e) polygon([[-W/2-vuelo,Hw-vuelo*tan(ang)],[0,Hp-6],[W/2+vuelo,Hw-vuelo*tan(ang)]]);
        polygon([[-W/2-30,Hw-30*tan(ang)],[0,Hp-6],[W/2+30,Hw-30*tan(ang)]]);
    }
}
module hueco_puerta(arco="redondo") {
    rotate([90,0,0]) translate([0,0,-L]) linear_extrude(2*L) {
        r = puerta_w/2;
        translate([-r, -1]) square([puerta_w, puerta_h - r + 1]);
        if (arco=="redondo") translate([0, puerta_h-r]) circle(r);
        else intersection() {   // ojival
            translate([-r, puerta_h-r]) square([puerta_w, r*1.6]);
            translate([r*0.6, puerta_h-r]) circle(r*1.6, $fn=96);
            translate([-r*0.6, puerta_h-r]) circle(r*1.6, $fn=96);
        }
    }
}
module marco_puerta(arco="redondo", e=4) {   // moldura alrededor de la puerta, en ambos frentes
    for (y=[-L/2, L/2]) translate([0,y,0]) rotate([90,0,0]) linear_extrude(3, center=true) difference() {
        offset(delta=e) puerta2d(arco); puerta2d(arco); translate([-100,-200]) square([200,200+zb]);
    }
}
module puerta2d(arco="redondo") {
    r = puerta_w/2;
    translate([-r, -1]) square([puerta_w, puerta_h - r + 1]);
    if (arco=="redondo") translate([0, puerta_h-r]) circle(r);
    else intersection() {
        translate([-r, puerta_h-r]) square([puerta_w, r*1.6]);
        translate([r*0.6, puerta_h-r]) circle(r*1.6, $fn=96);
        translate([-r*0.6, puerta_h-r]) circle(r*1.6, $fn=96);
    }
}
module ventana_lado(y, z, w=14, h=18, forma="rect") {
    for (sx=[-1,1]) translate([sx*W/2, y, z]) rotate([0,90,0]) translate([0,0,-10])
        linear_extrude(20) {
            if (forma=="rect") square([h, w], center=true);
            else if (forma=="ojival") intersection() { translate([-h/2,-w/2]) square([h*1.2,w]); for (s=[-1,1]) translate([0,s*w*0.3]) circle(w*0.8); }
            else circle(d=w);
        }
}
module estrella(r=8, e=3) { linear_extrude(e, center=true) polygon([for (i=[0:9]) let(a=90+i*36, rr=(i%2==0)?r:r*0.42) [rr*cos(a), rr*sin(a)]]); }
module muesca_bandas() { // la casa monta sobre las dos bandas del anillo
    for (s=[-1,1]) translate([s*(R-(rb_i+6)) - (s>0?0:0), 0, 0]) ;
}

// ---------- OPCIÓN 1: cabaña alpina con chimenea ----------
module opcion1() {
    color(madera*0.8) marco_puerta();
    color(madera) difference() {
        cuerpo();
        hueco_puerta("redondo");
        ventana_lado(0, 45);
        // troncos: ranuras horizontales suaves en los muros
        for (z=[zb+8:9:Hw-4]) for (sx=[-1,1]) translate([sx*W/2,0,z]) cube([1.6,L+2,1.6], center=true);
    }
    color(techo) techo2();
    // nieve en la cumbrera y el alero
    color(nieve) translate([0,0,Hp-2]) rotate([90,0,0]) cylinder(r=4.5, h=L+14, center=true);
    // chimenea
    color([0.7,0.3,0.25]) translate([W*0.2, L*0.22, Hw+10]) cube([14,14,52]);
    color(nieve) translate([W*0.2-1, L*0.22-1, Hw+60]) cube([16,16,4]);
    // corona sobre la puerta
    color([0.1,0.45,0.15]) translate([0,-L/2-2,puerta_h+14]) rotate([90,0,0]) rotate_extrude($fn=40) translate([8,0]) circle(2.6,$fn=16);
    color([0.8,0.1,0.1]) translate([0,-L/2-4.5,puerta_h+6.5]) sphere(2.4);
}

// ---------- OPCIÓN 2: casita de jengibre ----------
module opcion2() {
    color(jengibre) difference() {
        cuerpo();
        hueco_puerta("redondo");
        ventana_lado(0, 45, 18, 18, "redonda");
    }
    color(jengibre*0.85+[0.1,0.05,0.02]) techo2(8, 4.5);
    // glaseado ondulado en el borde del techo (frentes) y del alero
    color(glaseado) for (y=[-L/2-8.5, L/2+8.5]) for (s=[-1,1]) for (k=[0:7]) let(f=k/7)
        translate([s*(W/2+11)*(1-f), y, Hw-6 + (Hp-Hw+4)*f]) sphere(3.2);
    color(glaseado) for (s=[-1,1]) for (yy=[-L/2-6:9:L/2+6]) translate([s*(W/2+11.5), yy, Hw-8]) scale([1,1,1.3]) sphere(3.4);
    // marco de glaseado en la puerta (puntitos)
    color(glaseado) for (y=[-L/2-1, L/2+1]) for (a=[0:20:180]) translate([cos(a)*(puerta_w/2+4), y, puerta_h-puerta_w/2+sin(a)*(puerta_w/2+4)]) sphere(2.4);
    // bastones de caramelo a los lados de la puerta
    for (y=[-L/2-3, L/2+3]) for (s=[-1,1]) translate([s*(puerta_w/2+11), y, zb]) {
        color(glaseado) cylinder(r=2.6, h=60);
        color([0.85,0.1,0.1]) for (z=[3:9:57]) translate([0,0,z]) cylinder(r=2.75, h=3.5);
    }
    color(dorado) translate([0, -L/2-10, Hp+6]) rotate([90,0,0]) estrella(10, 4);
}

// ---------- OPCIÓN 3: capilla con campanario ----------
module opcion3() {
    color(piedra*0.85) marco_puerta("ojival", 5);
    color(piedra) difference() {
        cuerpo();
        hueco_puerta("ojival");
        for (y=[-25,25]) ventana_lado(y, 48, 12, 24, "ojival");
        // círculo (rosetón) en el frente, sobre la puerta
        rotate([90,0,0]) translate([0, puerta_h+14, -L]) cylinder(d=12, h=2*L);
    }
    color([0.25,0.32,0.45]) techo2();
    // campanario sobre la cumbrera, con aguja en punta
    color(piedra) translate([0, L*0.18, Hp-12]) difference() {
        translate([-11,-11,0]) cube([22,22,40]);
        for (r=[0,90]) rotate(r) translate([0,0,24]) rotate([90,0,0]) hull() { cylinder(d=10,h=30,center=true); translate([0,6,0]) cylinder(d=10,h=30,center=true); }
    }
    color([0.85,0.65,0.2]) translate([0, L*0.18, Hp+22]) sphere(4.5);
    color([0.25,0.32,0.45]) translate([0, L*0.18, Hp+28]) rotate(45) cylinder(r1=17, r2=0, h=42, $fn=4);
    color(dorado) translate([0, L*0.18, Hp+76]) rotate([90,0,0]) estrella(8, 3);
}

anillo();
if (opcion==1) opcion1(); else if (opcion==2) opcion2(); else opcion3();
