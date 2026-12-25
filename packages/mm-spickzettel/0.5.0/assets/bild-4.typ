#set page(fill: white)
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(
  title: [Chemie – Atombau],
  paper: "a6",
  theme-overrides: (
    colors: (primary: rgb("#15803d"), surface: rgb("#dcfce7"), border: rgb("#166534")),
    sizes: (radius: 2pt),
  ),
)

#topic(title: [Bausteine des Atoms])[
  #cell-columns[
    #cell(title: [Proton], align: center)[positiv, im Kern]
  ][
    #cell(title: [Neutron], align: center)[ungeladen, im Kern]
  ][
    #cell(title: [Elektron], align: center)[negativ, in der Hülle]
  ]
]
