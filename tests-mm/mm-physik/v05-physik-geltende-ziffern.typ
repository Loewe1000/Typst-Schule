// mm-physik 0.5.0: ohne `digits` berechnete Werte mit mindestens drei geltenden Ziffern, Reihen einheitlich.
// erwartet: 𝑈 = 0,0198
// erwartet: K in mA 0,0198 0,5000 2,0000
// erwartet: L in V 0,0200 0,0400
// erwartet: E in m 0,02 1,50
// erwartet: G in N 0,019 75 0,200 00
// erwartet: H in N 6 12
// erwartet: M in N 0,02 0,50
// erwartet: P in J 3,10 ⋅ 10−19 4,14 ⋅ 10−19
// erwartet: Q in m 0,00 1,25
#import "@preview/mm-physik:0.5.0": *
#set page(width: 22cm)
#let i = datensatz((100, 200, 300), name: $I$, unit: "mA")
#let u = datensatz((1.975, 3.95, 5.925), name: $U$, unit: "V")
#lineare-regression(x: i, y: u).math

#let c(werte, name, unit, ..args) = berechnung(x => x, datasets: (datensatz(werte, unit: unit),), name: name, unit: unit, prefix: none, ..args)
#messwerttabelle(c((0.01975, 0.5, 2), "K", "V/mA"))
#messwerttabelle(c((0.02, 0.04), "L", "V"))
#messwerttabelle(datensatz((0.02, 1.5), name: "E", unit: "m"))
#messwerttabelle(datensatz((0.01975, 0.2), name: "G", unit: "N"))
#messwerttabelle(c((6, 12), "H", "N"))
#messwerttabelle(c((0.01975, 0.5), "M", "N"), digits: 2)
#messwerttabelle(datensatz((3.1e-19, 4.14e-19), name: "P", unit: "J"))
#messwerttabelle(c((1e-17, 1.25), "Q", "m"))
