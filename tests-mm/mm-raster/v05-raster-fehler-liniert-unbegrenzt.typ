// mm-raster 0.5.0: Seite ohne feste Breite
// fehler: mm-raster.liniert: die verfügbare Breite ist unbegrenzt, zum Beispiel bei `#set page(width: auto)` – `width` angeben
#import "@preview/mm-raster:0.5.0": *
#set page(width: auto)
#liniert(3)
