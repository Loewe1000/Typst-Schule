# mm-physik

*Measurement tables, regressions, circuit symbols and constants for physics lessons.*

Werkzeuge für den Physikunterricht: Messwerttabellen aus Datensätzen,
berechnete Messreihen, sechs Regressionen mit gesetzter Gleichung,
Schaltzeichen für Schaltkreise und eine Sammlung von Naturkonstanten
(CODATA 2022).

Die Bausteine haben deutsche Namen (`datensatz`, `messdaten`, `berechnung`,
`messwerttabelle`, `lineare-regression` …, `schaltkreis`, `konstante`); alles
in den Klammern ist englisch.

## Verwendung

```typ
#import "@preview/mm-physik:0.5.0": *

#let t = datensatz((1, 2, 3, 4, 5), name: "Zeit", unit: "s")
#let s = datensatz((1.2, 4.8, 10.8, 19.2, 30.0), name: "Weg", unit: "m")
#let v = berechnung((s, t) => s / t, datasets: (s, t), name: "Tempo", unit: [m/s])

#messwerttabelle(t, s, v)

#let fit = quadratische-regression(x: t, y: s)
Ausgleichskurve: #fit.math

#constants.g.symbol = #constants.g.qty
```

## Einheiten und Messfehler

`berechnung` rechnet in Basiseinheiten: `"mA"` wird zu A, `"cm"` zu m, `"g"` zu
kg. Zusammengesetzte Einheiten wie `"m/s"` oder `"cm²"` bleiben, wie sie
dastehen; kommt eine Einheit auch in einer zusammengesetzten vor (`"km"` und
`"h"` in `"km/h"`), wird sie ebenfalls nicht umgerechnet.

Mit `error: 5%` streuen die berechneten Werte um höchstens ±5 %. `seed` wählt
andere Abweichungen:

```typ
#let i = datensatz((100, 200, 300), name: $I$, unit: "mA")
#let u = berechnung(i => 20 * i, datasets: (i,), name: $U$, unit: "V", error: 5%, seed: 3)

#messwerttabelle(i, u)
```

## Schaltkreise

Die eigenen Schaltzeichen (`source`, `lamp`, `ammeter`, `voltmeter`,
`multimeter`, `motor`, `generator`) kommen aus diesem Paket. Leitungen und alle
weiteren Bauteile stammen aus [zap](https://typst.app/universe/package/zap),
das das Dokument selbst importiert.

```typ
#import "@preview/mm-physik:0.5.0": schaltkreis, source, lamp, ammeter
#import "@preview/zap:0.4.0"

#schaltkreis({
  source("q", (0, 0), (0, 3))
  ammeter("a", (0, 3), (4, 3))
  lamp("l", (4, 3), (4, 0))
  zap.wire("l.out", (0, 0))
})
```

## Schriften

Das Paket bringt keine Schriften mit und setzt die Dokumentschrift ein.

## Lizenz

MIT, siehe `LICENSE`.
