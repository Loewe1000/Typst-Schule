// mm-raster 0.5.0: koordinatensystem nur mit Größe (0 liegt im Bereich, die
// positive Seite ist bei ungerader Zahl größer) und Bereiche ohne 0 (beide
// Achsen durchgehend in axis-stroke, Zahlen am Schnittpunkt daneben).
// erwartet: Drei mal eins 1 −1 0 1 2 Zehn breit
// erwartet: Zehn breit 1 −5 −4 −3 −2 −1 0 1 2 3 4 5 Bereiche
#import "@preview/mm-raster:0.5.0": *
#set page(width: 16cm, height: 60cm, margin: 1cm)
Drei mal eins
#koordinatensystem(width: 5cm, height: 3cm, axis-stroke: red, x-label: none, y-label: none)
Zehn breit
#koordinatensystem(width: 12cm, height: 3cm, x-label: none, y-label: none)
Bereiche ohne Null
#koordinatensystem(x-range: (-5, -2), y-range: (-5, -3), axis-stroke: red)
#koordinatensystem(x-range: (-2, 3), y-range: (3, 6), axis-stroke: red)
#koordinatensystem(x-range: (2, 6), y-range: (-2, 2), axis-stroke: red)
#koordinatensystem(x-range: (-2, 3), y-range: (-4, -1), axis-stroke: red, fill: yellow)
#koordinatensystem(x-range: (2, 6), y-range: (3, 5), axis-stroke: red)
Flexibel
#koordinatensystem(height: 1fr, axis-stroke: blue)
