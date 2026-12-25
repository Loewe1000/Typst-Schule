// mathematik 0.5.0: mit `avoid-graphs` stehen alle Zahlen im Bild, auch ohne
// Graph, mit Messreihe, mit Dezimalzahlen und mit verschobenem Ursprung.
// erwartet: 1200
// erwartet: −3
// erwartet: 0,5
#import "@schule/mathematik:0.5.0": *

#graphen($x^2 - 2x - 3$, domain: (x: (-3, 5), y: (-5, 6)), avoid-graphs: true, graded-grid: true)

#graphen(avoid-graphs: true)

#graphen(x => 100 * calc.exp(0.26 * x), domain: (x: (0, 10), y: (0, 1400)), step: (x: 1, y: (200, 100)), width: 8cm, height: 5cm, avoid-graphs: true)

#graphen($1/x$, domain: (x: (-1, 1), y: (-4, 4)), step: (x: 0.5, y: 1), width: 6cm, height: 6cm, avoid-graphs: true, marks: ((at: (0.5, 2), body: [P]),))

#graphen(datasets: ((x: (0, 1, 2, 3), y: (0, 1, 4, 9)),), width: 6cm, height: 5cm, avoid-graphs: true)

#graphen($x$, domain: (x: (2, 6), y: (3, 8)), avoid-graphs: true, step: none)
