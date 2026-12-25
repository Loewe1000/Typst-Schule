#import "@preview/mm-physik:0.5.0": *

#let t = datensatz((1, 2, 3, 4, 5), name: "Zeit", unit: "s")
#let s = datensatz((1.2, 4.8, 10.8, 19.2, 30.0), name: "Weg", unit: "m")
#let v = berechnung((s, t) => s / t, datasets: (s, t), name: "Tempo", unit: [m/s])

#messwerttabelle(t, s, v)

#let fit = quadratische-regression(x: t, y: s)
Ausgleichskurve: #fit.math

#constants.g.symbol = #constants.g.qty
