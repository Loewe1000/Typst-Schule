// mm-mathe 0.5.0: außerhalb des Definitionsbereichs bleibt der Graph leer.
#import "@preview/mm-mathe:0.5.0": graphen
#import "@preview/mm-physik:0.5.0": potenz-regression, wurzel-regression
#set page(width: auto, height: auto, margin: 5mm)

#graphen($sqrt(x)$, $ln(x)$, $1/x$, width: 8cm, height: 8cm)
#graphen($1/x$, domain: (0, 5))
#graphen($sqrt(4 - x^2)$, $1/(x - 1)^2$, $(x^2 - 1)/(x - 1)$, $x^(-1/2)$, $ln(x^2 - 4)$, avoid-graphs: true)
#graphen(x => if x < 1 { none } else { x }, x => if calc.abs(x) < 1 { none } else { -x }, x => float.nan)
#graphen($sqrt(x)$, areas: ((term: $sqrt(x)$, domain: (-2, 4)), (between: ($ln(x)$, $1/x$), domain: "intersections")))
#graphen(potenz-regression(x: (1, 2, 3), y: (1, 4, 9)).function, wurzel-regression(x: (1, 4, 9), y: (1, 2, 3)).function)
