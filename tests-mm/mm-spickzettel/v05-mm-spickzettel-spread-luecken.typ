// mm-spickzettel 0.5.0: `spread` im Lückenblatt – verdeckte Stellen bleiben verdeckt, die Zelle läuft nicht über.
// erwartet: Nicht verdeckt
// nicht: Geheime Antwort
// nicht: Geheimer Absatz
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Lücken], paper: "a6", spread: true, answers: false)
#topic(title: [Box])[
  #cell-rows(ratios: (1fr,))[
    #cell[
      Nicht verdeckt: #blank[Geheime Antwort]

      #blank(block: true)[Geheimer Absatz mit mehreren Wörtern, damit eine Fläche entsteht.]

      Ende
    ]
  ]
]
