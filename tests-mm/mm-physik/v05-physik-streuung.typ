// physik 0.5.0: `error` streut um höchstens ± den angegebenen Anteil,
// jede Reihe bekommt eigene Abweichungen.
#import "@preview/mm-physik:0.5.0": berechnung, datensatz
#let n = 400
#let x = datensatz(range(1, n + 1))
#let reihe(f, name: none) = berechnung(f, datasets: (x,), error: 10%, name: name, prefix: none).values
#let abweichung(werte, f) = werte.enumerate().map(((i, w)) => w / f(i + 1) - 1)
#let a = abweichung(reihe(x => 5 * x), x => 5 * x)
#let b = abweichung(reihe(x => 3 * x), x => 3 * x)
#assert(calc.max(..a) <= 0.1 and calc.min(..a) >= -0.1)
#assert(calc.max(..a) > 0.09 and calc.min(..a) < -0.09, message: "schöpft ±10 % nicht aus")
#assert(calc.abs(a.sum() / n) < 0.01, message: "Mittelwert nicht bei 0")
// Gleichverteilung auf [-0,1; 0,1]: Streuung 0,1/√3 = 0,0577
#assert(calc.abs(calc.sqrt(a.map(w => w * w).sum() / n) - 0.0577) < 0.004)
#assert(a.zip(b).all(((p, q)) => calc.abs(p - q) > 1e-9), message: "zwei Reihen mit gleichen Abweichungen")
#assert.eq(reihe(x => 5 * x), reihe(x => 5 * x))
