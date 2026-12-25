// mathematik 0.5.0: dreieck aus allen eindeutigen Stücken und aus Eckpunkten.
// erwartet: Seite c
// erwartet: 35°
// erwartet: Höhe
#import "@schule/mathematik:0.5.0": *

#import "@preview/cetz:0.4.2"

#dreieck(a: 3, b: 4, c: 5)
#dreieck(a: 3, b: 4, gamma: 90deg, right-angle: "arc")
#dreieck(c: 4, alpha: 40deg, beta: 60deg, angles: auto)
#dreieck(a: 4, alpha: 80deg, beta: 60deg)
#dreieck(a: 4, b: 3, alpha: 70deg, sides: ([1], none, [Seite c]))
#dreieck((0, 0), (5, 0), (6, 3), altitudes: (c: [Höhe], a: none), angles: (alpha: [35°]), rotation: 15deg)

#cetz.canvas({
  dreieck((0, 0), (4, 0), (4, 3), canvas: false, fill: yellow)
  rechter-winkel((3, 0), (0, 0), (0, 2), symbol: "arc")
  winkelbogen((3, 0), (0, 0), (0, 2), radius: 3mm, body: [lang])
})
