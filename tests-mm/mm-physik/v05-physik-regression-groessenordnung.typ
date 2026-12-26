// mm-physik 0.5.0: Regression mit sehr großen und sehr kleinen Zahlen (Photoeffekt,
// E = h f − W): kein Summand fällt weg, Gleichung und Diagramm in denselben Einheiten.
// erwartet: A 𝐸 = 6,63 ⋅ 10−34 Hz ⋅ 𝑓
// erwartet: − 3,00 ⋅ 10−19 J
// erwartet: 𝑓 in Hz
// erwartet: µA
// erwartet: cm²
// erwartet: kΩ
// nicht: 𝐸 = 0
// nicht: \^|uA|ohm
#import "@preview/mm-physik:0.5.0": *
#import "@preview/mm-mathe:0.5.0": graphen
#set page(width: 20cm, height: auto)
#let h = 6.626e-34
#let f = datensatz((5, 6, 7, 8), name: $f$, unit: "Hz", prefix: "e14")
#let e = datensatz((5, 6, 7, 8).map(x => h * x * 1e14 - 3e-19), name: $E$, unit: "J")
#let fit = lineare-regression(x: f, y: e)
A #fit.math

#assert(calc.abs(fit.coefficients.m / h - 1) < 1e-9)
// Dieselben Punkte liegen auf der Kurve, die das Diagramm in Hz zeichnet
#for (x, y) in f.values.zip(e.values) { assert(calc.abs((fit.function)(x * 1e14) / y - 1) < 1e-9) }
#let ev = datensatz(e.values.map(x => x / 1.602176634e-19), name: $E$, unit: "eV")
#graphen(lineare-regression(x: f, y: ev).function, datasets: ((x: f, y: ev),), width: 14cm, height: 6cm)

#lineare-regression(x: f, y: ev).math

// Rechenreste entfallen weiterhin
B #lineare-regression(x: (0.1, 0.2, 0.3), y: (0.3, 0.6, 0.9)).math

#quadratische-regression(x: f, y: datensatz((25, 36, 49, 64), unit: "V", name: $U$)).math

// I in mA: Achse und Kurve in A, Steigung in V/A
#let i = datensatz((100, 200, 300), name: $I$, unit: "A", prefix: "m")
#let u = datensatz((1.975, 3.95, 5.925), name: $U$, unit: "V")
#let g = lineare-regression(x: i, y: u)
C #g.math
#graphen(g.function, datasets: ((x: i, y: u),), width: 14cm, height: 6cm)

// Schreibweise der Einheiten in der Gleichung
#let a = datensatz((1, 2, 3), name: $A$, unit: "cm^2")
#let i = datensatz((2, 4, 7), name: $I$, unit: "uA")
#lineare-regression(x: a, y: i).math

#quadratische-regression(x: a, y: i).math

#potenz-regression(x: a, y: datensatz((2, 4, 7), name: $R$, unit: "kohm")).math
