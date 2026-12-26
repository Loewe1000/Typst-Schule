// mm-spickzettel 0.5.0 (lehrbuch): im leeren Blatt bleiben die Trennlinien zwischen Zellen stehen,
// die in einer Zelle mit Überschrift liegen; verdeckt wird nur ihr Inhalt.
// erwartet: Winkel
// nicht: geheim
// flaechen: 9
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: none, paper: "a6", theme: "lehrbuch", theme-overrides: (style: (paper: "plain")), visible: false)
#topic(title: [Thema])[
  #cell(title: [Winkel], inset: 0mm)[
    #cell-rows(ratios: (1fr, 1fr, 1fr, 1fr, 1fr, 1fr))[#cell[geheim]][#cell[geheim]][#cell[geheim]][geheim][#cell[geheim]][#cell[geheim]]
  ]
]
