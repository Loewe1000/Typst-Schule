// mm-spickzettel 0.5.0: ohne `answers: false` zeigt `blank` den Inhalt ganz normal.
// erwartet: Die Länge ist Geheimwort und
// erwartet: Absatzantwort
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Antworten], paper: "a5")

#topic(title: [Vektoren])[
  #cell[
    Die Länge ist #blank[Geheimwort] und bleibt sichtbar.

    #blank(block: true)[Absatzantwort]
  ]
]
