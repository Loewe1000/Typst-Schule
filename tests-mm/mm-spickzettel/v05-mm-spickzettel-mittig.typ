// mm-spickzettel 0.5.0: Inhalt steht senkrecht mittig (Vorgabe `valign: horizon`), auch mit `auto`-Zeilen,
// `1fr`, Zellen mit Überschrift und Bild-und-Text-Spalten; lose Zellen in einer Box bleiben vollständig.
// erwartet: Oben auto
// erwartet: Mitte
// erwartet: Spalte
// erwartet: Bild
// erwartet: Lose eins
// erwartet: Lose zwei
// erwartet: Lose drei
// erwartet: Unten
#import "@preview/mm-spickzettel:0.5.0": *

#set page(width: 12cm, height: 10cm)
#below(ratios: (1fr, 1fr))[
  #topic(title: [Raster])[
    #cell-rows(ratios: (auto, 1fr))[
      #cell(title: [auto])[Oben auto]
    ][
      #cell-columns[
        #cell(title: [Überschrift])[Spalte]
      ][
        #cell[Mitte]
      ][
        #cell(valign: bottom)[Unten]
      ][
        #cell[
          #grid(columns: (1fr, 1cm), column-gutter: 2mm,
            [Bild], rect(width: 1cm, height: 1cm, fill: blue))
        ]
      ]
    ]
  ]
][
  #topic(title: [Lose Zellen])[
    #cell[Lose eins]
    #cell[Lose zwei]
    #cell(title: [Titel])[Lose drei]
  ]
]
