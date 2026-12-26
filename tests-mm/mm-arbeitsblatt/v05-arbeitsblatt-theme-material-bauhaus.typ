// Theme, Kurzschreibweise und Material auf eigener Seite: kein Abbruch.
// erwartet: MATERIALTEXT
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], theme: "bauhaus", solutions: "at-end")
#aufgabe(title: [G])[
  + eins #loesung[L]
  + zwei
  #material(caption: [M])[MATERIALTEXT]
]
