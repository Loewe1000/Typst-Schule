// mm-raster 0.5.0: millimeter (Zentimeter vorn, Höhe/Breite, Zeichnung, flexibel)
// erwartet: Papier fest
// erwartet: Papier schmal
// erwartet: Papier flexibel
#import "@preview/mm-raster:0.5.0": *
#import "@preview/cetz:0.4.2": draw
#set page(paper: "a5")
Papier fest
#millimeter(4)
Papier schmal
#millimeter(height: 3.5cm, width: 7.3cm, stroke: rgb("#4A9"), overlay: [Hinweis])
#millimeter(2, annotations: { draw.line((0, 0), (3, 1), stroke: black) })
Papier flexibel
#millimeter(1fr)
