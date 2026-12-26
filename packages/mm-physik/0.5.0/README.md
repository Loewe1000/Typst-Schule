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
#let v = berechnung((s, t) => s / t, datasets: (s, t), name: "Tempo", unit: "m/s")

#messwerttabelle(t, s, v)

#let fit = quadratische-regression(x: t, y: s)
Ausgleichskurve: #fit.math

#constants.g.symbol = #constants.g.qty
```

## Einheiten und Messfehler

`berechnung` rechnet durchgehend in SI-Einheiten: Jeder Eingabewert wird vor der
Formel nach SI umgerechnet, das Ergebnis danach in die Zieleinheit. **Eine
physikalisch richtige Formel braucht deshalb nie einen Faktor wie 3,6 oder 60**;
ein eigener Faktor würde doppelt rechnen.

```typ
#let t = datensatz((1, 2, 3, 4), name: "Zeit", unit: "s")
#let s = datensatz((5, 12, 21, 32), name: "Weg", unit: "m")
#let v = berechnung((s, t) => s / t, datasets: (s, t), name: "Tempo", unit: "km/h")

#messwerttabelle(t, s, v)
```

Das Tempo steht mit 18, 21,6, 25,2 und 28,8 km/h in der Tabelle.

- Bekannt sind die SI-Einheiten mit allen Vorsätzen, dazu `min`, `h`, `d`, `a`
  (365,25 Tage), `l`, `t`, `u`, `ha`, `bar`, `atm`, `Torr`, `mmHg`, `eV`, `Wh`, `Ah`,
  `cal` (4,184 J), `PS` und `°` (wird zu rad, passend zu `calc.sin`).
- Zusammengesetzte Einheiten gehen als `"km/h"`, `"g/cm³"`, `"m^2"`, `"N m"`,
  `"m s⁻²"` oder `"J/(kg·K)"`, auch als Inhalt (`[m/s]`). Ein `/` gilt nur für die
  nächste Einheit oder Klammer.
- `°C`, `pH`, `dB`, `%` und unbekannte Einheiten werden nicht umgerechnet. In einer
  zusammengesetzten Einheit zählen sie als 1, die bekannten Teile werden
  umgerechnet: `"Klicks/min"` kommt als Klicks pro Sekunde in der Formel an. In
  `"J/(g·°C)"` ist `°C` damit eine Temperaturdifferenz.
- Ein Vorsatz in `unit` bleibt stehen: `unit: "kWh"` ergibt kWh. Eine einfache
  Einheit ohne Vorsatz (`"W"`) bekommt einen passenden, mit `prefix: none` nicht.
  `prefix: auto` wählt den Vorsatz auch bei `"kWh"` neu.

Die Regressionen rechnen nicht nach SI um: Aus V und mA wird eine Steigung in
V/mA. Ohne `digits` stehen berechnete Werte und Koeffizienten mit mindestens drei
geltenden Ziffern da; eingegebene Werte bekommen einheitlich so viele
Nachkommastellen wie der genaueste der Reihe (54, 108 und 13.5 werden zu 54,0,
108,0 und 13,5).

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
