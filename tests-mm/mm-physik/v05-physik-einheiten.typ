// physik 0.5.0: berechnung und Regression mit Einheiten, Zahlen von Hand nachgerechnet.
#import "@preview/mm-physik:0.5.0": *
#let gleich(a, b, was) = assert(calc.abs(a - b) <= 1e-12 * calc.abs(b), message: was + ": " + repr(a) + " statt " + repr(b))

// Rechnung mit Zusammensetzung: die Zahlen des Beispiels bleiben 2, 4, 6, 8
#let t = datensatz((1, 2, 3, 4), name: "Zeit", unit: "s")
#let s = datensatz((2, 8, 18, 32), name: "Weg", unit: "m")
#let v = berechnung((s, t) => s / t, datasets: (s, t), name: "Tempo", unit: "m/s")
#assert.eq(v.values, (2.0, 4.0, 6.0, 8.0))
#assert.eq(v.unit, "m/s")
#let rechne(f, unit, prefix: none, ..sätze) = berechnung(f, datasets: sätze.pos().map(((w, e)) => datensatz(w, unit: e)), unit: unit, prefix: prefix).values.map(w => calc.round(float(w), digits: 9))
#assert.eq(rechne((s, t) => s / t, "km/h", ((90, 180), "km"), ((1, 1.5), "h")), (90.0, 120.0))
#assert.eq(rechne((s, t) => s / t, "m/s", ((50, 150), "cm"), ((250, 500), "ms")), (2.0, 3.0))
#assert.eq(rechne((m, v) => m / v, "g/cm³", ((54,), "g"), ((20,), "cm³")), (2.7,))
#assert.eq(rechne((u, i) => u / i, "ohm", ((4, 8), "V"), ((200, 400), "mA")), (20.0, 20.0))
#assert.eq(rechne((u, i) => u / i, "kohm", ((4,), "V"), ((2,), "mA")), (2.0,))
#assert.eq(rechne((f, a) => f / a, "Pa", ((10,), "N"), ((0.5,), "m²")), (20.0,))
#assert.eq(rechne(t => 60 * t, "s", ((2,), "min")), (120.0,))
#assert.eq(rechne((a, b) => a * b, "cm²", ((3,), "cm"), ((4,), "cm")), (12.0,))
#assert.eq(rechne(n => n / 2, "mol", ((3,), "mol")), (1.5,))

// Automatischer Vorsatz
#let auto-satz(werte, unit) = { let d = berechnung(x => x, datasets: (datensatz(werte),), unit: unit); (d.values.map(w => calc.round(float(w), digits: 9)), d.unit) }
#assert.eq(auto-satz((1200, 2400), "Pa"), ((1.2, 2.4), "kPa"))
#assert.eq(auto-satz((0.02, 0.05), "A"), ((20.0, 50.0), "mA"))
#assert.eq(auto-satz((120, 240), "min"), ((120.0, 240.0), "min"))
#assert.eq(auto-satz((0.02,), "m²"), ((0.02,), "m²"))
#assert.eq(auto-satz((0.02,), "mol"), ((20.0,), "mmol"))
#assert.eq(auto-satz((500,), "rad"), ((500.0,), "rad"))
#assert.eq(auto-satz((4500,), "m/s"), ((4500.0,), "m/s"))

// Regression mit Vorsatz: U = R · I mit I in mA, Gleichung in V und A
#let i = datensatz((100, 200, 300), name: $I$, unit: "A", prefix: "m")
#let u = datensatz((2, 4, 6), name: $U$, unit: "V")
#let f = lineare-regression(x: i, y: u)
#gleich(f.coefficients.m, 20, "Steigung")
#gleich((f.function)(0.2), 4, "Funktion")
