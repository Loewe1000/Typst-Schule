// Mehrere Themen in einem Dokument: jede Box behält ihres, auch in verschachtelten Zellen,
// und nach der Box gilt wieder das Thema davor.
// erwartet: 2\.1 Zweite
// nicht: 1\.1
// nicht: 3\.1
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Wechsel], paper: "a4", theme: "kacheln")

#let inhalt(kopf) = cell-columns[
  #cell(title: kopf)[x]
][
  #cell-rows(ratios: (auto, 1fr))[#cell(title: [Kopf])[y]][#cell[z]]
]
#beside[
  #topic(title: [Karte])[#inhalt[Erste]]
][
  #set-theme("lehrbuch")
  #topic(title: [Band])[#inhalt[Zweite]]
][
  #set-theme("heft")
  #topic(title: [Zettel])[#inhalt[Dritte]]
]
