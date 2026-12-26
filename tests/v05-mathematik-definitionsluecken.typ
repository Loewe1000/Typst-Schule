// mathematik 0.5.0: außerhalb des Definitionsbereichs bleibt der Graph leer.
#import "@schule/mathematik:0.5.0": graphen
#import "@schule/physik:0.5.0": potenz-regression, wurzel-regression
#set page(width: auto, height: auto, margin: 5mm)

#graphen($sqrt(x)$, $ln(x)$, $1/x$, width: 8cm, height: 8cm)
#graphen($1/x$, domain: (0, 5))
#graphen($sqrt(4 - x^2)$, $1/(x - 1)^2$, $(x^2 - 1)/(x - 1)$, $x^(-1/2)$, $ln(x^2 - 4)$, avoid-graphs: true)
#graphen(x => if x < 1 { none } else { x }, x => if calc.abs(x) < 1 { none } else { -x }, x => float.nan)
#graphen($sqrt(x)$, areas: ((term: $sqrt(x)$, domain: (-2, 4)), (between: ($ln(x)$, $1/x$), domain: "intersections")))
#graphen(potenz-regression(x: (1, 2, 3), y: (1, 4, 9)).function, wurzel-regression(x: (1, 4, 9), y: (1, 2, 3)).function)
// Mehr als 100 Teilstriche bei der Vorgabe für die Schrittweite
#graphen($x$, domain: (x: (0, 300), y: (0, 300)), width: 8cm, height: 8cm)
#graphen($x$, domain: (x: (0, 100), y: (-100, 0)), width: 8cm, height: 8cm)
