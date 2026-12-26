// physik 0.5.0: Koeffizienten werden kaufmännisch gerundet, nicht abgeschnitten.
// Übertrag in wissenschaftlicher Schreibweise; Faktor 1 entfällt nur, wenn er gerundet 1 ist.
// erwartet: A 2,68 1,01 0,46 −1,24 7 0,00
// erwartet: B 1,00 ⋅ 104 2,00 ⋅ 10−3 1,24 3,00 ⋅ 105
// erwartet: C ?𝑦 ?= ?2,00 ?𝑥 ?\+ ?0,46
// erwartet: D ?𝑦 ?= ?0,99 ?𝑥 ?\+ ?1,01
// erwartet: E ?𝑦 ?= ?𝑥 ?\+ ?2
// erwartet: F ?𝑦 ?= ?𝑥2 ?− ?𝑥 ?\+ ?3
// erwartet: G ?𝑦 ?= ?3
// erwartet: H ?𝑦 ?= ?0,995 ?𝑥
// nicht: −0,00
#import "@preview/mm-physik:0.5.0": *
#let z = internal.format-number
A #z(2.675) #z(1.005) #z(0.455) #z(-1.235) #z(7) #z(0.001)

B #z(9999.9, notation: "scientific") #z(0.0019999, notation: "scientific") #z(1.235, notation: "scientific") #z(300000, notation: "scientific")

#let gerade(m, b) = lineare-regression(x: datensatz((0, 1, 2, 3)), y: datensatz((0, 1, 2, 3).map(x => m * x + b))).math
C #gerade(1.997, 0.457)

D #gerade(0.992, 1.008)

E #gerade(0.998, 2)

F #internal.format-simple-equation((1, -1, 3))

G #internal.format-simple-equation((0, 3))

H #internal.format-simple-equation((0.995, 0), digits: 3)

#messwerttabelle(datensatz((-0.001, 0.001, 1.5), digits: 2))
