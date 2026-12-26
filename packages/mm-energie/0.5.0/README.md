# mm-energie

*Draw energy accounts as squared columns for worksheets.*

Mit mm-energie zeichnen Sie Energiekonten für Arbeitsblätter in Physik und
Chemie: je Energieform eine karierte Spalte mit Schreiblinie und Beschriftung.
Die Spalten bleiben leer, damit die Klasse die Energiebalken selbst einträgt,
oder das Paket füllt sie bis zu den Werten, die Sie angeben.

![Drei leere karierte Spalten nebeneinander, darunter die Beschriftungen E kin, E pot und E ges](assets/bild-1.png)

## Schnellstart

```typ
#import "@preview/mm-energie:0.5.0": energy-sketch

#energy-sketch(($E_"kin"$, $E_"pot"$, $E_"ges"$))
```

Die Beschriftungen stehen in einem Array und können Text, Formeln oder anderer
Inhalt sein. Mit `none` bleibt eine Spalte unbeschriftet, mit `labeled: false`
bleiben alle Schreiblinien leer.

## Gefüllte Säulen

`values` nennt je Spalte den Kontostand, `max` den Wert der vollen Säule. Im
Beispiel hat ein Körper 4 J kinetische und 3 J potenzielle Energie, zusammen
also 7 J:

```typ
#import "@preview/mm-energie:0.5.0": energy-sketch

#energy-sketch(
  ($E_"kin"$, $E_"pot"$, $E_"ges"$),
  values: (4, 3, 7),
  max: 10,
  fills: (blue, red, green),
  height: 5cm,
  gutter: 6pt,
)
```

![Drei Spalten mit Säulen: E kin blau bis 4, E pot rot bis 3 und E ges grün bis 7 von zehn Kästchen](assets/bild-2.png)

Jede Spalte hat zehn Kästchen in der Höhe, bei `max: 10` steht ein Kästchen
also für 1 J. Die Werte liegen zwischen 0 und `max`. Negative Werte lehnt das
Paket mit einer Meldung ab, weil die Säulen bei 0 beginnen: Wählen Sie das
Nullniveau der potenziellen Energie so, dass kein Wert negativ wird. Mit `none`
bleibt eine Spalte leer. Das Paket rechnet nicht nach, ob die Summe stimmt.

## Optionen

| Parameter | Vorgabe | Bedeutung |
| --- | --- | --- |
| `labeled` | `true` | Beschriftungen zeigen (`true`) oder weglassen (`false`) |
| `height` | `3cm` | Höhe des Rasters, immer zehn Kästchen; die Breite einer Spalte ist vier Kästchen |
| `gutter` | `0pt` | Abstand zwischen den Spalten |
| `values` | `none` | Kontostände, je Spalte eine Zahl von 0 bis `max` oder `none` |
| `max` | `10` | Wert der vollen Säule |
| `fills` | `auto` | eine Farbe für alle Säulen oder je Spalte eine; `auto` ist Grau |
| `label-size` | `auto` | Schriftgröße der Beschriftung; `auto` richtet sich nach der Höhe |
| `label-gap` | `0pt` | zusätzlicher Abstand zwischen Raster und Beschriftung |
| `line-width` | `auto` | Länge der Schreiblinie als Anteil der Spaltenbreite, zum Beispiel `80%` |

Die Spalten sind schmal, deshalb passen vor allem kurze Beschriftungen. Bei
längeren Wörtern helfen eine größere `height`, mehr `gutter` oder eine kleinere
`label-size`. Stößt eine Beschriftung bei kleiner Höhe oben an das Raster,
rückt `label-gap` sie nach unten.

Mit `#let energy-sketch = energy-sketch.with(height: 4cm)` legen Sie eine
Voreinstellung für das ganze Blatt fest.

## Schriften

Das Paket nutzt die Schrift des Dokuments und braucht keine Zusatzschriften. Es
zeichnet mit CeTZ (`@preview/cetz`), das Typst beim ersten Import selbst lädt.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
