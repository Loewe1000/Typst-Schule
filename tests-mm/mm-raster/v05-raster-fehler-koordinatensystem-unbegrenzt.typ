// mm-raster 0.5.0: Seite ohne feste Breite, Bereich bis zum Rand
// fehler: mm-raster.koordinatensystem: die verfügbare Breite ist unbegrenzt
#import "@preview/mm-raster:0.5.0": *
#set page(width: auto)
#koordinatensystem(x-range: (0, auto))
