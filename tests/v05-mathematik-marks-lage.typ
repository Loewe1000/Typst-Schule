// mathematik 0.5.0: die Beschriftung eines Punkts steht dort, wo `position` es
// sagt: oben über, unten unter, rechts neben dem Punkt, unabhängig von der Größe.
// erwartet: Lage stimmt: true true true true true true true true
#import "@schule/mathematik:0.5.0": *

#set page(height: 40cm)

#let lagen = (
  "top-right": (1, -1), "top-left": (-1, -1), "bottom-right": (1, 1), "bottom-left": (-1, 1),
  "top": (0, -1), "bottom": (0, 1), "right": (1, 0), "left": (-1, 0),
)
#let marke(name) = [#metadata(name)#label(name)#box(width: 0pt)]
#for (i, lage) in lagen.keys().enumerate() {
  // Punkt bei (0, 0) mit Kreuz aus `annotations`, Beschriftung mit Messpunkt
  graphen(
    $x + 9$,
    domain: (x: (-2, 2), y: (-2, 2)),
    width: 3cm + i * 2mm,
    height: 2cm + calc.rem(i, 3) * 5mm,
    marks: ((at: (0, 0), body: marke("b" + str(i)), position: lage), (at: (0, 0), body: marke("p" + str(i)), position: "right", distance: 0pt)),
  )
}
#context [Lage stimmt: #lagen.values().enumerate().map(((i, (x, y))) => {
  let (b, p) = (locate(label("b" + str(i))).position(), locate(label("p" + str(i))).position())
  let vorzeichen(v) = if calc.abs(v.pt()) < 4.5 { 0 } else if v > 0pt { 1 } else { -1 }
  repr((vorzeichen(b.x - p.x), vorzeichen(b.y - p.y)) == (x, y))
}).join(" ")]
