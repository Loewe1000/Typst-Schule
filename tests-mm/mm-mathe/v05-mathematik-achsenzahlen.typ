// mm-mathe 0.5.0: Achsenzahlen überlappen nicht, die Schrittweite passt sich an.
// erwartet: 0,1 0,15 0,2 0,25 0,3
// erwartet: 0 20 40 60 80 100
// nicht: 0,12
#import "@preview/mm-mathe:0.5.0": graphen
#set page(width: auto, height: auto, margin: 5mm)

#graphen(datasets: ((x: (0.12, 0.2, 0.28), y: (1, 2, 3)),), width: 4cm, height: 4cm, domain: (x: (0.09, 0.31)))
#pagebreak()
#graphen($0.1 x$, domain: (x: (0, 100), y: (0, 10)), width: 5cm, height: 5cm)
#pagebreak()
#graphen($0.1 x$, domain: (x: (0, 100), y: (0, 10)), step: (x: 5, y: 1), width: 7cm, height: 5cm)
