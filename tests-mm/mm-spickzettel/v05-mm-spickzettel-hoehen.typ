// mm-spickzettel 0.5.0: Höhen nach Inhalt (`auto`), eine Zelle füllt mit `1fr` den Rest,
// der Inhalt steht oben; `topic(height: auto)` nimmt nur die Höhe des Inhalts.
// erwartet: Oben
// erwartet: Rest
// erwartet: Links
// erwartet: Rechts
// erwartet: Niedrig
#import "@preview/mm-spickzettel:0.5.0": *

#set page(width: 10cm, height: 8cm)
#below(ratios: (auto, 1fr))[
  #topic(title: [Kurz], height: auto)[#cell[Niedrig]]
][
  #topic(title: [Lang])[
    #cell-rows(ratios: (auto, 1fr))[
      #cell(title: [Oben])[Oben]
    ][
      #cell(title: [Rest])[Rest]
    ]
  ]
]
#pagebreak()
#topic(title: [Spalten])[
  #cell-columns[#cell(title: [Links])[Links]][#cell(title: [Rechts])[Rechts]]
]
