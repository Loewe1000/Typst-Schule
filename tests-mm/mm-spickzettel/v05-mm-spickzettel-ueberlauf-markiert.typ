// mm-spickzettel 0.5.0: `mark-overflow` kennzeichnet eine Box, deren Inhalt abgeschnitten wird.
// erwartet: zu lang
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Zu voll], paper: "a6", mark-overflow: true)
#beside[
  #topic(title: [Zu viel])[#cell[#lorem(130)]]
][
  #topic(title: [Passt])[#cell[kurz]]
]
