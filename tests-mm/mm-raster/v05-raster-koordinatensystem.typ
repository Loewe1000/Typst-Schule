// mm-raster 0.5.0: koordinatensystem (Bereiche, Einheit, ohne Gitter/Zahlen, Breite, flexible Höhe)
// erwartet: System Vorgabe
// erwartet: System ohne Gitter
// erwartet: System mit Breite
// erwartet: System flexibel
#import "@preview/mm-raster:0.5.0": *
#import "@preview/cetz:0.4.2": draw
#set page(paper: "a5", height: 40cm)
System Vorgabe
#koordinatensystem()
System ohne Gitter
#koordinatensystem(
  x-range: (-1, 6), y-range: (0, 4), unit-size: 0.7cm, grid: false, ticks: false, arrows: false,
  x-label: none, y-label: none,
)
#koordinatensystem(x-range: (0, 3), y-range: (-2, 2), grid-step: 0.5, tick-step: 0.5, x-label: [t in s], y-label: [v])
#koordinatensystem(x-range: (0, 10), y-range: (0, 10), fill: luma(250), annotations: { draw.line((0, 0), (10, 10), stroke: red) })
System mit Breite
#koordinatensystem(x-range: (-2, auto), y-range: (-2, 3), width: 9cm, unit-size: 0.5cm)
System flexibel
#koordinatensystem(x-range: (0, auto), y-range: (0, auto), height: 1fr)
