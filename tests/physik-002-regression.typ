// physik 0.0.2: Koeffizienten gerundet statt abgeschnitten, Übertrag, Faktor 1, Präfix.
// erwartet: A 2,68 1,01 0,46 −1,24 7
// erwartet: B 1,00 ⋅ 104 2,00 ⋅ 10−3
// erwartet: C ?𝑦 ?= ?2,00 ?𝑥 ?\+ ?0,46
// erwartet: D ?𝑦 ?= ?0,99 ?𝑥 ?\+ ?1,01
// erwartet: E ?𝑦 ?= ?−2 ?𝑥 ?\+ ?6
// erwartet: G ?𝑈 = 0,02
// erwartet: mA
// erwartet: F ?𝑦 ?= ?−0,50 ?𝑥2
#import "@schule/physik:0.0.2": *
#import "/physik/0.0.2/regressionen.typ": format-number
A #for w in (2.675, 1.005, 0.455, -1.235, 7) [#format-number(w) ]

B #for w in (9999.9, 0.0019999) [#format-number(w, notation: "sci") ]

#let gerade(m, b) = lineare_regression(datensatz($x$, none, (0, 1, 2, 3)), datensatz($y$, none, (0, 1, 2, 3).map(x => m * x + b))).math
C #gerade(1.997, 0.457)

D #gerade(0.992, 1.008)

E #gerade(-2, 6)

F #quadratische_regression(datensatz($x$, none, (0, 1, 2, 3)), datensatz($y$, none, (0, -0.5, -2, -4.5))).math

#let i = datensatz($I$, "A", (100, 200, 300), prefix: "m")
#let u = datensatz($U$, "V", (2, 4, 6))
#let f = lineare_regression(i, u)
// Zahlen bleiben in mA, die Einheit der Steigung ist V/mA
#assert(calc.abs(f.m - 0.02) < 1e-9)
G #f.math
