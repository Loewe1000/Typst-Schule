// mm-spickzettel 0.5.0: `mark-overflow` meldet nichts, wenn alles passt.
// erwartet: kurz
// nicht: Inhalt zu lang
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Passt], paper: "a6", mark-overflow: true)
#beside[
  #topic(title: [A])[
    #cell-rows(ratios: (auto, 1fr))[#cell(title: [x])[kurz]][#cell(title: [y])[auch kurz]]
  ]
][
  #topic(title: [B])[#cell[kurz]]
]
