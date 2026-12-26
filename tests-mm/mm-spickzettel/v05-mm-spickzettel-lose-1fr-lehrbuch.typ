// mm-spickzettel 0.5.0 (lehrbuch): eine lose Zelle mit Überschrift und `1fr`-Zeilen darin bekommt den
// Rest der Box; zu langer Inhalt wird gemeldet statt stumm abgeschnitten.
// erwartet: Inhalt zu lang
// erwartet: Danach
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Lose], paper: "a6", theme: "lehrbuch", mark-overflow: true)
#topic(title: [Thema])[
  #cell[Davor]
  #cell(title: [Winkel], inset: 0mm)[
    #cell-rows(ratios: (1fr, 1fr))[#cell[eins]][#cell[#for i in range(1, 25) [Zeile #i \ ]]]
  ]
  #cell(title: [Schluss])[Danach]
]
