# mm-physik

*Measurement tables, regressions, circuit symbols and constants for physics lessons.*

Werkzeuge für den Physikunterricht: Messwerttabellen aus Datensätzen,
berechnete Messreihen, sechs Regressionen mit gesetzter Gleichung,
Schaltzeichen für Schaltkreise und eine Sammlung von Naturkonstanten.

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
  lamp("l", (4, 3), (4, 0))
  ammeter("a", (2, 3), (2, 0))
  zap.wire("q.out", "a.in")
  zap.wire("a.out", "l.in")
  zap.wire("l.out", "q.in")
})
```

## Umstieg von älteren Versionen

Alte Funktionsnamen (zum Beispiel `lineare_regression`) brechen beim
Kompilieren mit einer Meldung ab, die den neuen Namen nennt.

## Schriften

Das Paket bringt keine Schriften mit und setzt die Dokumentschrift ein.

## Lizenz

MIT, siehe `LICENSE`.
