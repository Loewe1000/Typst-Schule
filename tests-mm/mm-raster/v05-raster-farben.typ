// mm-raster 0.5.0: Hintergrund und Achsenfarbe gelten auch für Beschriftungen,
// Zahlen und Pfeilspitzen; große Zeilen lassen Platz bis zum folgenden Text.
// erwartet: Danach
#import "@preview/mm-raster:0.5.0": *
#kariert(items: ([a], [b]), fill: yellow)
#punktiert(items: ([a], [b]), fill: yellow)
#koordinatensystem(x-range: (-3, 3), y-range: (-2, 2), axis-stroke: red, fill: yellow)
#koordinatensystem(x-range: (0, 6), y-range: (0, 2), axis-stroke: 1pt + blue, fill: yellow)
#liniert(2, line-height: 4cm)
Danach
