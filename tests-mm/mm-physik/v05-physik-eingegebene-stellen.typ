// mm-physik 0.5.0: eingegebene Werte bekommen so viele Nachkommastellen wie der genaueste der Reihe.
// erwartet: A in g 54,0 108,0 13,5
// erwartet: B in s 1 2 4
// erwartet: C in V 2,10 3,90 6,05
// erwartet: D in m 0,0125 12,0000
// erwartet: E in J 3,1 ⋅ 10−19 4,0 ⋅ 10−19
// erwartet: F in A 5 ⋅ 10−5 3 ⋅ 10−5
// erwartet: G in m 0,667 1,333
// erwartet: H in g 27,00 6,75
// erwartet: I in N 1,50 2,00
#import "@preview/mm-physik:0.5.0": *
#set page(width: 22cm)
#let d(werte, name, unit, ..args) = messwerttabelle(datensatz(werte, name: name, unit: unit, ..args))
#d((54, 108, 13.5), "A", "g")
#d((1, 2, 4), "B", "s")
#d((2.1, 3.9, 6.05), "C", "V")
#d((0.0125, 12), "D", "m")
#d((3.1e-19, 4e-19), "E", "J")
#d((5e-5, 3e-5), "F", "A")
#d((2 / 3, 4 / 3), "G", "m") // Rechenergebnis: drei geltende Ziffern
#let m = datensatz((54, 13.5), unit: "g")
#messwerttabelle(berechnung(m => m / 2, datasets: (m,), name: "H", unit: "g"))
#d((1.5, 2), "I", "N", digits: 2)
