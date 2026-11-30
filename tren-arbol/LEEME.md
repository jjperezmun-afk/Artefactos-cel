# Soporte de tren para el árbol de Navidad

Modelo paramétrico: `tren_arbol.scad`. Los STL listos para imprimir están en `stl/`.

## Piezas
| Archivo | Cantidad | Notas |
|---|---|---|
| `prueba.stl` | 1 | **Imprime esta primero**: comprueba el canal de la vía y el calce de las colas de milano |
| `buje_a.stl` + `buje_b.stl` | 1 de cada | Abrazadera partida para el poste de Ø23 |
| `brazo.stl` | 6 | Va en diagonal sobre la cama |
| `seg_a.stl` | 6 | Segmento que se apoya en un brazo (lleva el agujero del perno) |
| `seg_b.stl` | 6 | Segmento que cuelga entre dos A |

PLA: 3 paredes; 15 % de relleno en los segmentos; 4 paredes y 25 % en los brazos y el buje. No necesita soportes.

## Montaje (sin herramientas)
1. Elige una corona de ramas a media altura. Dobla hacia arriba o hacia abajo las ramas de la corona de encima para dejar espacio.
2. Pon `buje_a` contra el poste, apoyado sobre la corona de bisagras. Baja `buje_b` desde arriba, deslizando las lengüetas por las ranuras.
3. Baja cada brazo desde arriba a su ranura. Los brazos quedan apoyados también sobre las ramas.
4. Pon cada `seg_a` sobre la punta de un brazo, con el perno en el agujero. Después baja cada `seg_b` entre dos A, encajando las colas de milano.
5. Pon la vía en el canal y acomoda las ramas para que tapen la estructura sin tocar el tren.

## Parámetros a ajustar
- `R`: radio de la línea central de la vía armada en círculo. Mide el diámetro exterior del círculo, réstale el ancho de la vía y divide por 2.
- `via_ancho`: ancho total de la vía.
- `holgura`: si las colas de milano quedan duras, súbela a 0.3; si quedan sueltas, bájala a 0.2.

Límite de cama: con `R` mayor que unos 355 mm el brazo ya no cabe en diagonal y habría que dividirlo.
