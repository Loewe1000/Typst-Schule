// mm-raster 0.5.0: x-range erwartet ein Tupel
// fehler: mm-raster.koordinatensystem: `x-range` erwartet ein Tupel `(min, max)`, zum Beispiel `(-5, 5)`; bis zum Rand: `(min, auto)`, bekam `5` (int)
#import "@preview/mm-raster:0.5.0": *
#koordinatensystem(x-range: 5)
