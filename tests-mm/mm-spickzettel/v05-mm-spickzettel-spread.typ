// mm-spickzettel 0.5.0: `spread` verteilt freien Platz zwischen den Blöcken einer Zelle
// (an `summify`, `topic` und `cell`); verdeckte Fassungen behalten dieselben Abstände.
// erwartet: Erster Absatz
// erwartet: Zweiter Absatz
// erwartet: Dritter Absatz
// erwartet: Obergrenze
// erwartet: Blatt weit
#import "@preview/mm-spickzettel:0.5.0": *

#set page(width: 12cm, height: 10cm)
#below[
  #topic(title: [Zelle])[
    #cell-rows(ratios: (1fr,))[
      #cell(spread: true)[
        Erster Absatz

        Zweiter Absatz

        Dritter Absatz
      ]
    ]
  ]
][
  #topic(title: [Box], spread: 1cm)[
    #cell-rows(ratios: (1fr,))[
      #cell[Obergrenze

      Zweiter Absatz]
    ]
  ]
]
#pagebreak()
#show: summify.with(title: [Blatt], paper: "a6", spread: true)
#topic(title: [Weit])[#cell-rows(ratios: (1fr,))[#cell[Blatt weit

zweiter Block]]]
