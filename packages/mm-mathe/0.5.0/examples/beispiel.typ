#import "@preview/mm-mathe:0.5.0": *

#graphen(
  $x^2 - 2$,
  (term: $0,5 x + 1$, accent: red, labels: ((x: 2, body: $g$),)),
  domain: (x: (-3, 3), y: (-3, 5)),
  areas: ((between: ($x^2 - 2$, $0,5 x + 1$), domain: "intersections"),),
  marks: ((at: (0, -2), body: [$S$], position: "bottom-right"),),
)

#let sb = steckbrief("f(0)=2", "f'(0)=0", "f(2)=0", "f'(2)=0")
Ansatz #sb.ansatz, Ergebnis #sb.math

#kreisdiagramm((("Äpfel", 35), ("Birnen", 45), ("Kirschen", 20)), legend-position: "bottom")

#geogebra-algebra($v = vec(2, 1, 5)$, $P = (3, 1, -3)$)
