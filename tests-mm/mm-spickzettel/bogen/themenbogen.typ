// Gemeinsamer Bogen der Thementests (thema-<name>-<fassung>.typ): alles, was ein
// Thema gestalten muss. Liegt im Unterordner, damit runtests.py ihn nicht selbst prüft.
#import "@preview/mm-spickzettel:0.5.0": *

#let bogen(theme, ..args) = {
  show: summify.with(title: [Titel #theme], paper: "a3", theme: theme, spread: true, mark-overflow: true, ..args)

  below(ratios: (2fr, 1fr))[
    #beside(ratios: (2fr, 1fr))[
      // Spalten mit verschachtelten Zeilen und eigenem Akzent
      #topic(title: [Raster], accent: rgb("#4f46e5"))[
        #cell-columns(ratios: (1fr, 1fr, 1fr))[
          #cell-rows(ratios: (auto, 1fr, 1fr))[
            #cell(title: [Eins])[Text mit #blank[Geheimnis] Lücke.]
          ][
            #cell(title: [Oben], valign: top)[Inhalt oben]
          ][
            #cell(valign: bottom)[Zelle ohne Überschrift]
          ]
        ][
          #cell(title: [Verteilt], align: center)[
            Absatz eins

            $ a^2 + b^2 = c^2 $

            #note[Hinweis im Kasten]
          ]
        ][
          #cell(title: [Verschachtelt], inset: 0mm)[
            #cell-rows(ratios: (1fr, 1fr))[
              #cell[Innen eins]
            ][
              #cell-columns[#cell[Innen zwei]][#cell[Innen drei]]
            ]
          ]
        ]
      ]
    ][
      // lose Zellen ohne Anordnung
      #topic(title: [Lose])[
        #cell(title: [Lose eins])[Inhalt eins]
        #cell[Lose ohne Kopf]
        #section[Abschnitt]
        #cell[Lose drei]
      ]
    ]
  ][
    #beside[
      #topic[#cell[Box ohne Titel]]
    ][
      #topic(title: [Flach], height: auto)[#cell(title: [Kurz])[Inhalt flach]]
    ][
      #topic(title: [Bloßes])[
        #cell-rows(ratios: (auto, 1fr))[#cell(title: [Kopf])[Inhalt]][#pad(2mm)[Text ohne Zelle]]
      ]
    ]
  ]
}
