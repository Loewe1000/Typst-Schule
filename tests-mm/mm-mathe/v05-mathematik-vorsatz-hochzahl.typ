// mm-mathe 0.5.0: Vorsatz vor negativer Hochzahl wie in mm-physik (1 ms⁻¹ = 1000 s⁻¹).
#import "/packages/mm-mathe/0.5.0/src/daten.typ": prefix-scale
#import "@preview/mm-physik:0.5.0": internal, datensatz, lineare-regression
#import "@preview/mm-mathe:0.5.0": graphen
#set page(width: auto, height: auto, margin: 5mm)

#assert.eq(prefix-scale("m", "s⁻¹"), 1000.0)
#assert.eq(prefix-scale("c", "m^(-2)"), 10000.0)
#for vorsatz in (none, auto, "m", "k", "c", "u", "e14", "e-3") {
  for unit in (none, "s", "s⁻¹", "s^-1", "s^(-1)", "s^(−1)", "s⁻²", "m²", "m^2", "m2", "m³", "m^12", "m²/s", "m/s²", "m s⁻²", "N m", "kg·m²",
    "1/s", "(m/s)²", "°", "Ω", "%", "Foo⁻¹", [m²], [s⁻¹], [s#super[−1]], $m^2$, $s^(-1)$, $m/s$, $m^2/s$, $Omega$) {
    assert.eq(prefix-scale(vorsatz, unit), internal.prefix-scale(vorsatz, unit), message: repr((vorsatz, unit)))
  }
}
// Die Punkte liegen auf der Ausgleichsgeraden
#let t = datensatz((1, 2, 3), name: $t$, unit: "s")
#let f = datensatz((0.002, 0.004, 0.006), name: $f$, unit: "s⁻¹", prefix: "m")
#let fit = lineare-regression(x: t, y: f)
#assert(calc.abs((fit.function)(2) - 4) < 1e-9)
#graphen(fit.function, datasets: ((x: t, y: f),), width: 5cm, height: 5cm)
