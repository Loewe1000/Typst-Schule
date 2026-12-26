// mm-raster 0.5.0: Seite ohne feste Breite
// fehler: mm-raster.kariert: die verfügbare Breite ist unbegrenzt, zum Beispiel bei `#set page(width: auto)` – `columns` oder `width` angeben
#import "@preview/mm-raster:0.5.0": *
#set page(width: auto)
#kariert(3)
