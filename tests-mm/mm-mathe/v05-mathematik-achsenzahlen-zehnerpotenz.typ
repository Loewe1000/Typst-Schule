// mm-mathe 0.5.0: sehr große und sehr kleine Achsenzahlen als a · 10ⁿ.
// erwartet: 1 ⋅ 1014
// erwartet: 1 ⋅ 10−4
// erwartet: 0,5 ⋅ 10−3
// erwartet: 2 ⋅ 105
// erwartet: 50000
// nicht: 00000000
// nicht: 0,0001
#import "@preview/mm-mathe:0.5.0": graphen
#set page(width: auto, height: auto, margin: 5mm)

#graphen(datasets: ((x: (1, 2, 3), y: (1e14, 2.5e14, 5e14)),), width: 6cm, height: 5cm)
#pagebreak()
#graphen(datasets: ((x: (0.0001, 0.0003, 0.0005), y: (1, 2, 3)),), width: 8cm, height: 5cm)
#pagebreak()
#graphen($x^2$, domain: (x: (-300000, 600000), y: (0, 1e11)), width: 9cm, height: 5cm)
#pagebreak()
#graphen($x$, domain: (x: (-300000, 600000), y: (-0.0005, 0.0008)), width: 9cm, height: 6cm, avoid-graphs: true)
#pagebreak()
#graphen($x$, domain: (x: (0, 0.002), y: (0, 2)), step: (x: 0.0005, y: 1), width: 7cm, height: 4cm)
#pagebreak()
// unter 100000 bleibt alles ausgeschrieben
#graphen($x$, domain: (x: (0, 60000), y: (0, 60000)), width: 7cm, height: 4cm)
