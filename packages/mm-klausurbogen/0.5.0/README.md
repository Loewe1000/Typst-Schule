# mm-klausurbogen

Klausurbögen im A3-Querformat zum Falten: kariertes oder liniertes Schreibfeld
mit Korrekturrand, Kopf mit Namenszeile und ein Ergebnisdruck, der
Punktetabelle, Note und Notenschlüssel aus einer CSV-Datei auf die
beschriebenen Bögen setzt.

## Import

```typ
#import "@preview/mm-klausurbogen:0.5.0": klausurboegen
```

Der Baustein heißt `klausurboegen`. Er braucht das Paket `mm-raster`, das Typst
automatisch lädt.

## Beispiele

```typ
#import "@preview/mm-klausurbogen:0.5.0": klausurboegen

// leerer Bogen mit Kopf
#klausurboegen(
  title: "Physik",
  subtitle: "Schwingungen und Wellen",
  teacher: "MÜ",
  class: "Q1",
  date: "15.05.2026",
)

// liniert, Korrekturrand an der Falz
#klausurboegen(title: "Deutsch", pattern: "lines", correction-margin-side: "inside")

// Blankobogen ohne Kopf
#klausurboegen()
```

Ergebnisdruck: Die Zeilen einer CSV-Datei (`results: csv("ergebnisse.csv")`,
dazu `overprint: true`) werden auf die beschriebenen Bögen gesetzt. Die Datei
hat eine Kopfzeile, eine Zeile mit den Maximalpunkten und dann je Schüler eine
Zeile; Spalte 1 ist der Name, Spalte 2 die Note, ab Spalte 3 stehen die
Aufgaben (Teilaufgaben als `"A1 a)"` oder `"A1.1"`).

```typ
#import "@preview/mm-klausurbogen:0.5.0": klausurboegen

#let rows = (
  ("Name", "Note", "A1 a)", "A1 b)", "A2"),
  ("", "", "3", "4", "5"),
  ("Anna Beispiel", "12", "3", "3.5", "4"),
)

#klausurboegen(title: "Physik", class: "Q1", teacher: "MÜ", results: rows, overprint: true)
```

## Logo

Der Kopf trägt standardmäßig kein Logo (`logo: none`); dann entfällt auch der
Untertitel. Ein eigenes Logo wird als Inhalt übergeben, nicht als Dateiname:

```typ
#klausurboegen(title: "Mathematik", subtitle: "Klausur 1", logo: image("logo.svg"))
```

`logo: "logo.svg"` (ein String) wird mit einer Fehlermeldung abgelehnt.

## Schriften

Der Bogen ist für die freie Schrift Source Sans 3 gesetzt; dahinter stehen die Ersatzschriften Fira Sans, PT Sans und New Computer Modern Sans.
Ist sie nicht installiert, fällt der Text der Reihe nach auf Source Sans 3,
Fira Sans, PT Sans und New Computer Modern Sans zurück. Das Paket liefert keine
Schriften mit.

## Lizenz

MIT, siehe `LICENSE`.
