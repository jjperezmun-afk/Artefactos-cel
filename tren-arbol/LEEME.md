# Soporte de tren para el árbol de Navidad

Modelo paramétrico: `tren_arbol.scad`. Los STL listos para imprimir están en `stl/`.

## Piezas
| Archivo | Cantidad | Notas |
|---|---|---|
| `prueba4.stl` | 1 | **v2 (anillo 67,9 cm)**: trozo de seg A nuevo; pruébalo en un brazo que ya tienes antes de imprimir los 12 |
| `prueba3.stl` | 1 | Prueba del calce brazo–buje (trozo de buje + raíz de brazo) |
| `prueba.stl` | 1 | **Imprime esta primero**: comprueba el canal de la vía y el calce de las colas de milano |
| `buje_a.stl` + `buje_b.stl` | 1 de cada | Abrazadera partida para el poste de Ø23 |
| `brazo.stl` | 6 | Va en diagonal sobre la cama |
| `seg_a.stl` | 6 | Segmento que se apoya en un brazo (bloque central con ranura de cola de milano) |
| `seg_b.stl` | 6 | Segmento que cuelga entre dos A |

PLA: 3 paredes; 15 % de relleno en los segmentos; 4 paredes y 25 % en los brazos y el buje. No necesita soportes.

## Montaje (sin herramientas)
1. Elige una corona de ramas a media altura. Dobla hacia arriba o hacia abajo las ramas de la corona de encima para dejar espacio.
2. Pon `buje_a` contra el poste, apoyado sobre la corona de bisagras. Baja `buje_b` desde arriba, deslizando las lengüetas por las ranuras.
3. Baja cada brazo desde arriba a su ranura. Los brazos quedan apoyados también sobre las ramas.
4. Apoya cada `seg_a` en la punta de su brazo, un poco más hacia el tronco, y deslízalo hacia afuera: la lengüeta del brazo entra en la ranura del bloque central hasta el tope. Así queda trabado hacia arriba.
5. Baja cada `seg_b` entre dos A, encajando las colas de milano. Con el anillo cerrado, ningún A puede volver a deslizarse.
6. Pon la vía en el canal y acomoda las ramas para que tapen la estructura sin tocar el tren.

## Parámetros a ajustar
- `R`: radio de la línea central de la vía armada en círculo. Mide el diámetro exterior del círculo, réstale el ancho de la vía y divide por 2.
- `via_ancho`: ancho total de la vía.
- `holgura`: si las colas de milano quedan duras, súbela a 0.3; si quedan sueltas, bájala a 0.2.

Límite de cama: con `R` mayor que unos 355 mm el brazo ya no cabe en diagonal y habría que dividirlo.

## Decoración modular
- El anillo tiene **24 enchufes cuadrados** (2 por segmento) en la banda exterior de nieve.
- Cada decoración lleva el mismo enchufe en su base. Se unen con un **pin suelto** (`pin.stl`, 5×5×9,4 mm) que se imprime acostado para que sea resistente. Imprime unos 10 pines.
- `deco_pino.stl` es un pinito de ejemplo para probar el sistema.
- Para diseñar decoraciones nuevas usa `deco_base.scad`: `base_deco()` ya incluye el enchufe. Nada que quede por encima de la banda puede ir hacia la vía, porque chocaría con el tren; las piezas tienen que crecer hacia afuera.

## Túnel de piedra (`tunel_piedra.stl`)
- Cubre una curva completa de vía (36°) y se fija con 2 pines en los enchufes del segmento B que tapa.
- Espacio libre interior: unos 10 cm de alto y 6 cm de ancho. Para cambiarlo: `python3 gen/gen_tunel_piedra.py ALTO ANCHO tunel_piedra_geo.scad` y volver a exportar.
- Se imprime parado sobre su base, sin soportes. Gris, o blanco y pintado.

## Decoraciones detalladas (cada pieza de un solo color)
| Archivo | Color sugerido | Notas |
|---|---|---|
| `deco_mono_nieve.stl` | Blanco | 1 pieza, sin soportes. Ojos y boca grabados: se pueden marcar con plumón |
| `deco_cartel_letrero.stl` | Verde o rojo | Se imprime acostado. Opcional: en Bambu Studio, agrega un cambio de color en la capa de 3 mm y las letras salen de otro color con la misma impresora |
| `deco_cartel_base.stl` | Igual al letrero | Los postes del letrero entran a presión en sus ranuras |
| `deco_puente.stl` | Rojo o gris oscuro | Se monta así: saca un segmento B del anillo, deslízalo dentro del puente y vuelve a ponerlo |

El muñeco y el cartel van con un `pin.stl` en cualquier enchufe. El texto del cartel se cambia en `deco_figuras.scad` (`texto_cartel`).

## Uniones en cuña (brazo–buje y brazo–segmento)
Las dos uniones del brazo son colas de milano ligeramente cónicas: entran holgadas y se aprietan solas al llegar al tope, sin quedar con juego.
- Brazo → buje: se baja el brazo hasta el fondo de la ranura.
- Brazo → segmento: se desliza el segmento hacia afuera hasta el tope. La unión mide unos 19 mm de largo.
- Si quedan muy duras, sube `cuna_c0` en `tren_arbol.scad`; si quedan sueltas, bájalo.

## v2 — anillo corregido al tamaño real de la vía

La vía mide **67,9 cm de diámetro exterior** (26,75 pulgadas), no 72 cm. Radio de la línea central: `R = 325` (antes 345).

- **Se mantienen** buje y brazos v1 (`R_brazo = 345`). El seg A nuevo lleva la ranura en la misma posición de antes, ahora bajo el piso del canal; por eso el piso del anillo pasa de 3 a 7 mm.
- **Reimprimir:** 6 `seg_a.stl` + 6 `seg_b.stl` (v2), `tunel_piedra.stl` y `deco_puente.stl` (dependen del radio).
- **Sin cambios:** pines, muñeco de nieve y cartel.
- Montaje: igual que antes. Primero los A sobre los brazos (se meten desde el lado del tronco y se empujan hacia afuera hasta el tope); después se bajan los B entre ellos.

## Cabaña alpina (reemplaza al túnel de piedra) — `cabana_tunel.scad`

| Archivo | Cantidad | Notas |
|---|---|---|
| `cabana_muros.stl` | 1 | Color de los muros (ej. café). Parada, base en la cama, sin soportes |
| `cabana_techo.stl` | 1 | Color del techo (ej. rojo). Tal como va puesto, aleros en la cama, sin soportes |
| `pin.stl` | 2 | Fijan la cabaña a los 2 enchufes del segmento |

- Va centrada sobre cualquier segmento (A o B); la ventana grande mira hacia **afuera** del árbol.
- El techo se apoya sobre los frentes y lo centran dos costillas interiores: se saca levantándolo.
- Puerta: 58 mm de ancho y 92 mm de alto libre sobre las bandas.

## Granero navideño (2 colores) — `granero_tunel.scad`

| Archivo | Color | Cómo imprimir |
|---|---|---|
| `granero_cuerpo.stl` | Rojo | Parado, base en la cama, sin soportes |
| `granero_techo.stl` | Blanco | Parado sobre un extremo (tal como sale el STL), sin soportes |
| `granero_marcos.stl` | Blanco | Plano, cara vista en la cama: marcos de puerta (adelante y atrás), 2 ventanitas de altillo, marco de la ventana lateral y 4 X de las puertas |
| `granero_hojas.stl` | Rojo | Plano: las 2 hojas de puerta (borde redondo con media esfera arriba y abajo) |
| `pin.stl` | — | 2 pines para fijarlo a los enchufes del segmento |

- Los marcos se calzan a presión con pestañas en agujeros del cuerpo (una gota de pegamento si quedan sueltos).
- La ventana grande va hacia **afuera** del árbol. Puerta: vano de 70 × 90 mm; con las hojas abiertas quedan 58 mm libres para el tren.
- Puertas (bisagra a presión, escondida en el vano): a cada hoja se le calza una X blanca por cada cara. Para colgarla: apoya la bolita inferior en el hueco del piso, en la esquina del vano, con la hoja algo inclinada hacia afuera; luego empuja la parte de arriba hacia adentro, bajo el dintel, hasta que la bolita haga *click* en su hueco (entra por una ranurita en el marco blanco). La hoja gira entre ~85° y ~96° del muro: el canto del vano la frena al abrir y un botoncito en el piso no la deja cerrarse sobre la vía. Para sacarla, tira de la parte de arriba hacia afuera.

## Familia en el vagón (opción 4: todos con gorro de Santa)

Archivos: `familia_vagon.scad` (base y vista), `gen/gen_kawaii.py` (Juan José y Loreto en estilo kawaii, tomando como guía de estilo un modelo del usuario: cabeza grande, ojos de disco con ranura, nariz de bolita, sonrisa grabada, orejas en C, pelo en mechones con líneas, gorro de Santa con punta doblada, bufanda) y `gen/gen_perros.py` (adapta los modelos de perros del usuario: orienta, escala, quita la argolla de llavero, agrega gorro de Santa, placa y hueco).
Vagón: interior 96 × 23 mm, pared 18 mm.

| Archivo | Cómo imprimir |
|---|---|
| `familia_base.stl` | Plano, tal como sale. Entra a presión en el vagón (0,3 mm de juego por lado); trae las 4 espigas y las tarimas (5 mm) que suben a todos para que las caras asomen sobre la pared |
| `familia_juanjo.stl`, `familia_loreto.stl` | Sentados, base en la cama. Soportes tipo árbol (barbilla, banda y punta del gorro, brazos). Capa 0,08–0,12 mm |
| `familia_benjamin.stl`, `familia_federico.stl` | De pie sobre su placa. Soportes tipo árbol (barbilla, gorro, cola) |

- Orden (de atrás hacia adelante): Juan José, Loreto, Benjamín, Federico. Todos miran hacia adelante.
- Cada figura tiene un hueco cuadrado abajo y se enchufa en su espiga de la base. Si queda suelta, una gota de pegamento.
- Mejor con capa de 0,08–0,12 mm. Pinta las figuras antes de enchufarlas. Ojos y boca van pintados: a este tamaño la boquilla no los marca.
- Guía de pintura: Juan José, pelo castaño oscuro y barba corta; Loreto, pelo castaño claro; Benjamín, todo blanco con nariz negra; Federico, blanco con orejas y ojo derecho negros. Gorros rojos con borde y pompón blancos.
