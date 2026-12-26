// Schritte in Kästen, Material und Tabellen bleiben eine Aufzählung; eine
// Aufgabe im Kasten hat Teilaufgaben.
// erwartet: 1\. Schritt-A
// erwartet: 2\. Schritt-B
// erwartet: a\) TEIL-A
// erwartet: b\) TEIL-B
// erwartet: a\) eins
// erwartet: 1\. Tipp-A
// erwartet: 2\. Tipp-B
// erwartet: 2\. Weltkrieg
// erwartet: b\) zwei
// erwartet: 1\. Material-A
// erwartet: 2\. Material-B
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], theme: "klar")
#memo[
  + Schritt-A
  + Schritt-B
]
#memo[#aufgabe(title: [Im Kasten])[
  + TEIL-A
  + TEIL-B
]]
#aufgabe(title: [G])[
  + eins
  #tip[
    1. Tipp-A
    2. Tipp-B
  ]
  #table[2. Weltkrieg]
  + zwei
  #material(caption: [M])[
    1. Material-A
    2. Material-B
  ]
]
