# Soporte de tren para el árbol de Navidad

Modelo paramétrico: `tren_arbol.scad`. Los STL listos para imprimir están en `stl/`.

## Piezas
| Archivo | Cantidad | Notas |
|---|---|---|
| `prueba2.stl` | 1 | Prueba del calce brazo–segmento (punta de brazo + bloque central) |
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

## Túnel (`tunel.stl`)
- Cubre un segmento B completo y se fija con 2 pines en sus enchufes. Por dentro copia la forma del anillo, así que calza encima sin moverse.
- Espacio libre interior: unos 10 cm de alto y 6,2 cm de ancho. Ajustable con `tunel_alto` y `tunel_ancho` en `tunel.scad`.
- Se imprime parado sobre su base, sin soportes; el techo en ojiva se sostiene solo.
- Ocupa 243 × 133 × 135 mm (cabe en la P2S). Pesa unos 175 g con 2 paredes y 7 % de relleno.
