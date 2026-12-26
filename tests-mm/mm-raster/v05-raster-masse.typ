// mm-raster 0.5.0: Maße der Felder. Ohne Breitenangabe nie breiter als der
// Text, `height` gilt auch mit `items`, `em` als Kästchengröße geht.
// erwartet: Breite true true true true
// erwartet: Punkte true
// erwartet: Hoehe true true true
// erwartet: Overlay innen
#import "@preview/mm-raster:0.5.0": *
#let breite(feld, platz) = measure(feld, width: platz).width
#let gleich(a, b) = calc.abs((a - b).pt()) < 0.6
#context {
  [Breite ]
  // 7,3 cm sind 14 ganze Kästchen, 16 cm genau 32
  [#gleich(breite(kariert(2), 7.3cm), 7cm) ]
  [#gleich(breite(kariert(2), 16cm), 16cm) ]
  [#gleich(breite(kariert(2, grid-size: 0.1cm), 0.7cm), 0.7cm) ]
  [#gleich(breite(kariert(2, columns: 3), 16cm), 1.5cm)]
  parbreak()
  [Punkte #(breite(punktiert(2), 7.3cm) < 7.1cm)]
  parbreak()
  [Hoehe ]
  [#gleich(measure(kariert(height: 5cm, items: ([a], [b])), width: 9cm).height, 5cm) ]
  [#gleich(measure(kariert(items: ([a], [b])), width: 9cm).height, 2cm) ]
  [#gleich(measure(kariert(3, grid-size: 1em, columns: 4), width: 9cm).height, 3em.to-absolute())]
}
#kariert(4, columns: 8, overlay: [Overlay innen, lang genug für einen Umbruch im Feld])
