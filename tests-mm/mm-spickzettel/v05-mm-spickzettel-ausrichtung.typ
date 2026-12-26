// mm-spickzettel 0.5.0: waagerechte (`align`) und senkrechte (`valign`) Ausrichtung der Zelle.
// erwartet: Mitte
// erwartet: Unten
// erwartet: Rechts
#import "@preview/mm-spickzettel:0.5.0": *

#set page(width: 12cm, height: 6cm)
#topic(title: [Lage])[
  #cell-columns[
    #cell(title: [Mitte], valign: horizon, align: center)[Mitte]
  ][
    #cell(title: [Unten], valign: bottom)[Unten]
  ][
    #cell(title: [Rechts], align: right)[Rechts]
  ]
]
