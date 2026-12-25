// mathematik 0.5.0: Diagramm ohne Werte hat eine brauchbare Achse, eine leere Reihe steht in der Legende.
// erwartet: 10
// erwartet: 5b
#import "@schule/mathematik:0.5.0": *

#saeulendiagramm((("Mo", none), ("Di", none)))
#saeulendiagramm((("Mo", (3, none)), ("Di", (2, none))), legend: ([5a], [5b]))
