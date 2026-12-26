// mm-physik 0.5.0: ein in `unit` geschriebener Vorsatz bleibt, automatisch nur ohne Vorsatz oder mit `prefix: auto`.
// erwartet: E in kWh 0,300 3,000 1,440
// erwartet: 𝐸 = 3 kWh
#import "@preview/mm-physik:0.5.0": *
#set page(width: 22cm)
#let P = datensatz((100, 2000, 60), name: "P", unit: "W")
#let h = datensatz((3, 1.5, 24), name: "t", unit: "h")
#let E(unit, ..args) = berechnung((p, t) => p * t, datasets: (P, h), name: "E", unit: unit, ..args)
#let wie(d) = (d.unit, d.values)

#messwerttabelle(E("kWh"))
#assert.eq(wie(E("kWh")), ("kWh", (0.3, 3.0, 1.44)))
#assert.eq(wie(E([kWh])), ([kWh], (0.3, 3.0, 1.44)))
#assert.eq(wie(E("MJ")), ("MJ", (1.08, 10.8, 5.184)))
#assert.eq(wie(E("kWh", prefix: none)), ("kWh", (0.3, 3.0, 1.44)))
// ausdrücklich `auto`
#assert.eq(wie(E("kWh", prefix: auto)), ("Wh", (300.0, 3000.0, 1440.0)))
// ohne Vorsatz in `unit` wählt das Paket
#assert.eq(wie(E("Wh")), ("Wh", (300.0, 3000.0, 1440.0)))
#let gleich(werte, unit, ziel) = wie(berechnung(x => x, datasets: (datensatz(werte, unit: unit),), unit: ziel))
#assert.eq(gleich((0.02, 0.5), "A", "A"), ("mA", (20.0, 500.0)))
#for (werte, unit) in (((0.02, 0.5), "mA"), ((0.002, 5), "kg"), ((2000, 5000), "cm"), ((0.01, 3), "µF"), ((5000,), "hPa"), ((0.5,), "kΩ")) {
  let (neu, zahlen) = gleich(werte, unit, unit)
  assert.eq(neu, unit)
  assert(zahlen.zip(werte).all(((a, b)) => calc.abs(a - b) < 1e-12), message: unit)
}
// datensatz lässt Werte und Einheit stehen, die Regression rechnet in der geschriebenen Einheit
#assert.eq(wie(datensatz((0.3, 3000), unit: "kWh")), ("kWh", (0.3, 3000)))
#let t = datensatz((1, 2, 3), name: $t$, unit: "h")
#let e = berechnung(t => 3000 * t, datasets: (t,), name: $E$, unit: "kWh")
#let fit = lineare-regression(x: t, y: e)
#fit.math
#assert(calc.abs(fit.coefficients.m - 3) < 1e-9)
