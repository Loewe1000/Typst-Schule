// mm-spickzettel 0.5.0: Text ohne `cell` in einer Anordnung bekommt den Innenabstand einer Zelle,
// auch hinter einer `set`-Regel; in einer Reihe mit `height: auto` steht der niedrigere Inhalt mittig.
// erwartet: Loser
// erwartet: Punkt
// erwartet: Einzug gleich, Mitte stimmt
#import "@preview/mm-spickzettel:0.5.0": *

// Marke hinter einem Wort: am Anfang stünde sie am Rand der Zelle statt in der Zeile
#let marke(name) = [#box(width: 0pt, height: 1pt)#label(name)]
#let ort(name) = locate(label(name)).position()

#show: summify.with(title: none, paper: "a5")
#topic(title: [Box])[
  #set text(size: 9pt)
  #cell-rows(ratios: (auto, 1fr, 1fr))[
    #cell-columns(height: auto)[#cell[Kurz#marke("kurz")]][#cell[Eins#marke("hoch") \ zwei \ drei \ vier \ fünf]]
  ][
    #cell[Wort#marke("zelle") in der Zelle. #context [
      Einzug #if calc.abs(ort("zelle").x - ort("lose").x) < 0.01pt [gleich] else [verschieden],
      Mitte #if ort("kurz").y > ort("hoch").y + 10pt [stimmt] else [falsch]
    ]]
  ][
    Wort#marke("lose") Loser Text
    - Punkt
  ]
]
