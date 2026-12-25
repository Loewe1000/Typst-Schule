// Koordinatensysteme: ausweichende Zahlen, zwei Gitterstärken, Punkte, Flächen.
#import "@schule/mathematik:0.5.0": graphen, steckbrief

#set page(paper: "a4", margin: 1.8cm)
#set text(lang: "de")
#set heading(numbering: "1.")

= Parabel mit Scheitel und Nullstellen

#graphen(
  (term: $x^2 - 2x - 3$, accent: rgb("#1F6F8B"), labels: ((x: 3.7, body: $f$, position: "bottom-right"),)),
  domain: (x: (-3, 5), y: (-5, 6)),
  step: (1, 0.5),
  graded-grid: true,
  avoid-graphs: true,
  marks: (
    (at: (1, -4), body: $S$, position: "bottom-right", symbol: "o"),
    (at: (-1, 0), body: $N_1$, position: "top-left", symbol: "o"),
    (at: (3, 0), body: $N_2$, position: "top-right", symbol: "o"),
  ),
  width: 8cm,
  height: 9cm,
)

= Wachstum mit verschieden langen Achsen

#graphen(
  x => 100 * calc.exp(0.26 * x),
  domain: (x: (0, 10), y: (0, 1400)),
  step: (x: 1, y: (200, 100)),
  labels: ([Zeit in h], [Anzahl]),
  graded-grid: true,
  avoid-graphs: true,
  width: 11cm,
  height: 6cm,
)

#pagebreak()

= Fläche zwischen zwei Graphen

#graphen(
  $x^2$,
  $x + 2$,
  domain: (x: (-3, 3), y: (-1, 6)),
  areas: ((between: ($x^2$, $x + 2$), domain: "intersections"),),
  avoid-graphs: true,
)

= Steckbrief: Funktion aus Bedingungen

#let gesucht = steckbrief("f(0)=2", "f'(0)=0", "f(2)=0", "f'(2)=0")
#gesucht.condition-system

Ergebnis: #gesucht.math

#graphen(gesucht.function, domain: (x: (-1, 3), y: (-1, 3)), avoid-graphs: true)
