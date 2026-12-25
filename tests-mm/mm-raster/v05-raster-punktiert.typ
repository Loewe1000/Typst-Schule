// mm-raster 0.5.0: punktiert (Zeilen, Breite, Beschriftung, flexible Höhe)
// erwartet: Punkte fest
// erwartet: Punkte schmal
// erwartet: Beschriftet
// erwartet: Punkte flexibel
#import "@preview/mm-raster:0.5.0": *
#set page(paper: "a5")
Punkte fest
#punktiert(4)
Punkte schmal
#punktiert(3, columns: 8, grid-size: 0.8cm, dot-size: 2pt, stroke: blue)
#punktiert(height: 2cm, width: 6cm, overlay: [Beschriftet], fill: none)
#punktiert(items: ([A:], [B:]), item-rows: 3)
Punkte flexibel
#punktiert(1fr)
