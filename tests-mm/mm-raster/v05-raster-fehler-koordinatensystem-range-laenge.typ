// mm-raster 0.5.0: y-range braucht zwei Werte
// fehler: mm-raster.koordinatensystem: `y-range` erwartet genau zwei Werte, bekam 3 – ein Tupel `(min, max)`, zum Beispiel `(-5, 5)`; bis zum Rand: `(min, auto)`
#import "@preview/mm-raster:0.5.0": *
#koordinatensystem(y-range: (1, 2, 3))
