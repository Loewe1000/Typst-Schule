// mathematik 0.0.2: außerhalb des Definitionsbereichs bleibt der Graph leer,
// Berührstellen begrenzen Flächen, der Achsentitel nennt das Präfix.
// erwartet: 𝐼 ?in ?mA
#import "@schule/mathematik:0.0.2": *
#import "@schule/physik:0.0.2": datensatz
#set page(width: auto, height: auto, margin: 5mm)
#graphen($sqrt(x)$, $ln(x)$, $1/x$, size: 8)
#graphen(x => if x < 1 { none } else { x }, (term: $1/x$, domain: (0, 5)))
#graphen($x^2 (x - 3)$, fills: ((term: $x^2 (x - 3)$, domain: "auto"),))
#graphen(datensätze: (datensatz($I$, "A", (1, 2, 3), prefix: "m"), datensatz($U$, "V", (2, 4, 6))))
#graphen(datensätze: ((x: datensatz($t$, "s", (1, 2, 3)), y: datensatz($I$, "A", (1, 2, 4), prefix: "m")), (x: datensatz($t$, "s", (1, 2, 3)), y: datensatz($I$, "A", (0.001, 0.002, 0.003)))), size: 6)
#graphen(datensätze: (datensatz($f$, "Hz", (5, 6, 7), prefix: "e14"), datensatz($U$, "V", (2, 4, 6))))
// Mehr als 100 Teilstriche bei der Vorgabe für die Schrittweite
#graphen($x$, x: (0, 300), y: (0, 300), size: 8)
#graphen($x$, x: (0, 100), y: (-100, 0), size: 8)
