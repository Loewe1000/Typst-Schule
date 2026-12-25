# mm-energie

Draw energy accounts as squared columns for worksheets.

Energiekonten für Arbeitsblätter in Physik und Chemie: je Energieform eine karierte Spalte mit Beschriftung, in die die Energiebalken eingezeichnet werden.

## Verwendung

```typ
#import "@preview/mm-energie:0.5.0": energy-sketch

#energy-sketch(($E_"kin"$, $E_"pot"$, $E_"ges"$))
```

Die Beschriftungen stehen in einem Array und können Text, Formeln oder Inhalt sein. Mit `none` bleibt eine Spalte unbeschriftet.

## Optionen

```typ
#import "@preview/mm-energie:0.5.0": energy-sketch

#energy-sketch(
  ($E_"kin"$, $E_"pot"$, $E_"ges"$),
  labeled: false,  // true: Beschriftungen zeigen, false: weglassen
  height: 5cm,     // Höhe des Rasters (immer 10 Zeilen)
  gutter: 6pt,     // Abstand zwischen den Spalten
  values: (4, 7, 3),          // optional: Säulen bis value/max füllen
  max: 10,                    // Wert der vollen Säule
  fills: (blue, red, green),  // optional: Farbe je Spalte oder eine für alle
  label-size: 10pt,           // optional: Schriftgröße der Beschriftung
  label-gap: 2pt,             // optional: Abstand Raster–Beschriftung
  line-width: 80%,            // optional: Länge der Schreiblinie
)
```

Mit `energy-sketch.with(height: 2cm)` lassen sich Voreinstellungen für ein ganzes Blatt festlegen.

## Öffentliche Namen

`energy-sketch`. Das Untermodul `internal` enthält Helfer ohne zugesicherte Schnittstelle.

## Schriften

Das Paket nutzt die Schrift des Dokuments und braucht keine Zusatzschriften. Es verwendet intern CeTZ (`@preview/cetz`), das beim ersten Import automatisch geladen wird.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
