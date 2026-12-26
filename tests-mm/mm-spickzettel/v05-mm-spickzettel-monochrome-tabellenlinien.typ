// erwartet: Kopf
// erwartet: Linien
// grau: ja
#import "@preview/mm-spickzettel:0.5.0": *
#show: summify.with(title: "Linien", monochrome: true)

// Linien einer Tabelle als Funktion, als Liste und ohne Farbe
#cell(title: "Kopf")[
  #table(columns: 2, stroke: (x, y) => if y > 0 { (top: 1pt + red) }, [a], [b], [c], [d])
  #table(columns: 2, stroke: (_, y) => if y > 0 { (top: 1pt) }, [a], [b], [c], [d])
  #table(columns: 2, stroke: (1pt + blue, 1pt + green), [a], [b], [c], [d])
]
