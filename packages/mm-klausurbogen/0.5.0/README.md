# mm-klausurbogen

Klausurbögen im A3-Querformat zum Falten: kariertes oder liniertes Schreibfeld
mit Korrekturrand, Kopf mit Namenszeile und ein Ergebnisdruck, der
Punktetabelle, Note und Notenschlüssel aus einer CSV-Datei auf die
beschriebenen Bögen setzt.

## Import

```typ
#import "@preview/mm-klausurbogen:0.5.0": klausurboegen
```

Das Paket hat genau einen Baustein: `klausurboegen`. Er setzt eigene A3-Seiten
und steht am besten in einer eigenen Datei.

## Der leere Bogen

```typ
#import "@preview/mm-klausurbogen:0.5.0": klausurboegen

#klausurboegen(
  title: "Physik",
  subtitle: "Schwingungen und Wellen",
  teacher: "MÜ",
  class: "Q1",
  date: "15.05.2026",
)
```

![Außenseite eines karierten A3-Bogens: links Seite 4, rechts Seite 1 mit Titel, Untertitel, Datum, Kurs, Name und Ergebnis](assets/bild-1.png)

Das PDF hat zwei A3-Seiten: außen die Seiten 4 und 1, innen 2 und 3. Gedruckt
wird quer und beidseitig, Wenden an der kurzen Kante; einmal in der Mitte
gefaltet ergibt das vier A4-Seiten. Unter der Namenszeile bleibt Platz für die
Punktetabelle und den Notenschlüssel.

Ohne `title` entsteht ein Blankobogen ohne Kopf und Seitenzahlen:

```typ
#import "@preview/mm-klausurbogen:0.5.0": klausurboegen

#klausurboegen()
```

## Schreibfeld und Korrekturrand

```typ
#import "@preview/mm-klausurbogen:0.5.0": klausurboegen

#klausurboegen(
  title: "Deutsch",
  class: "9b",
  date: "12.10.2026",
  pattern: "lines",
  correction-margin-side: "inside",
  correction-margin-blank: false,
)
```

![Linierter A3-Bogen, der Korrekturrand liegt an der Falz und ist durch eine rote Linie abgegrenzt](assets/bild-2.png)

- `pattern: "lines"` liniert das Schreibfeld, `line-height` ist der
  Zeilenabstand. Bei `"squares"` bestimmt `grid-size` die Kästchengröße.
- Der Korrekturrand liegt außen am Blattrand oder mit `"inside"` an der Falz.
- Er bleibt weiß. Mit `correction-margin-blank: false` läuft das Muster durch,
  und eine Linie grenzt den Rand ab.

## Folgebogen

Für einen zweiten Bogen oder einen Prüfungsvorschlag gibt es einen kleineren
Kopf ohne „Ergebnis:“:

```typ
#import "@preview/mm-klausurbogen:0.5.0": klausurboegen

#klausurboegen(
  title: "Physik",
  class: "Q1",
  continuation: true,
  points-table: false,
  proposal: "Vorschlag A",
)
```

## Ergebnisdruck

Nach der Korrektur kommen die Bögen noch einmal in den Drucker: Mit
`overprint: true` entsteht je Schülerin und Schüler eine Seite, die nur
Punktetabelle, Prozentsatz, Note und Notenschlüssel enthält.

```typ
#import "@preview/mm-klausurbogen:0.5.0": klausurboegen

#let rows = (
  ("Name", "Note", "A1 a)", "A1 b)", "A2", "A3.1", "A3.2"),
  ("", "", "3", "4", "5", "2", "6"),
  ("Anna Beispiel", "12", "3", "3.5", "4", "2", "5"),
  ("Ben Muster", "1", "1", "", "2", "0", "1"),
)

#klausurboegen(
  title: "Physik",
  subtitle: "Wellen",
  class: "Q1",
  teacher: "MÜ",
  date: "15.05.2026",
  results: rows,
  overprint: true,
  overprint-name: true,
)
```

![Kopf eines Bogens nach dem Ergebnisdruck: 87,50 Prozent, 12 Punkte, darunter Punktetabelle und Notenschlüssel](assets/bild-3.png)

Die Kopfangaben (`title`, `subtitle`, `logo` …) müssen dieselben sein wie beim
leeren Bogen, sonst sitzt die Tabelle an einer anderen Stelle. Druckt der
Drucker versetzt, gleicht `offset: (dx: 1mm, dy: -2mm)` das aus.
`overprint-name: true` setzt den Namen klein über „Name:“, zur Kontrolle der
Reihenfolge.

### Aufbau der CSV-Datei

Meist kommen die Zeilen aus einer Datei: `results: csv("ergebnisse.csv")`.

```csv
Name,Note,A1 a),A1 b),A2,A3.1,A3.2
,,3,4,5,2,6
Anna Beispiel,12,3,3.5,4,2,5
Ben Muster,1,1,,2,0,1
```

- **Zeile 1** ist die Kopfzeile, **Zeile 2** enthält die möglichen Punkte, ab
  **Zeile 3** folgt je Schülerin und Schüler eine Zeile.
- **Spalte 1** ist der Name, **Spalte 2** die Note, ab **Spalte 3** stehen die
  Aufgaben.
- Teilaufgaben heißen `A1 a)` oder `A1.1`. Buchstabe und Nummer kommen aus der
  Kopfzeile, `A1 c)` bleibt also „c)“. Die Spalten dürfen verstreut stehen; in
  der Tabelle stehen Teilaufgaben immer bei ihrer Aufgabe.
- Gleichnamige Spalten werden addiert, zum Beispiel wenn eine Teilaufgabe in
  zwei Teilen bewertet wurde.
- Punkte stehen mit Dezimalpunkt (`3.5`). Eine leere Zelle zählt 0 Punkte,
  leere Zeilen werden übersprungen.
- Summenspalten werden übersprungen: eine Spalte `A1`, wenn es `A1 a)` gibt,
  und Spalten, deren mögliche Punkte ein Leerzeichen enthalten (`7.00  7/7`).
- Mehr Punkte als möglich sind ein Fehler. Für Zusatzpunkte legst du eine eigene
  Spalte mit 0 möglichen Punkten an.

### Note und Notenschlüssel

Die Note steht in der CSV-Datei und wird **nicht berechnet**. Das Paket druckt
sie so, wie sie dort steht, und vergleicht sie nicht mit dem Notenschlüssel. Der
Notenschlüssel darunter ist fest eingebaut; die Grenzen werden auf halbe Punkte
aufgerundet:

| `stage` | Noten | ab … Prozent der Punkte |
|---|---|---|
| `"sek-2"` | 15 bis 0 Punkte | 95, 90, 85, 80, 75, 70, 65, 60, 55, 50, 45, 40, 33, 27, 20, 0 |
| `"sek-1"` | 1 bis 6 | 87,5, 75, 62,5, 50, 20, 0 |

Gilt bei dir ein anderer Schlüssel, passt der Ergebnisdruck nicht.

## Logo

Ein Logo wird als Inhalt übergeben, nicht als Dateiname:

```typ no-run
#import "@preview/mm-klausurbogen:0.5.0": klausurboegen

#klausurboegen(title: "Mathematik", subtitle: "Klausur 1", logo: image("logo.svg"))
```

## Alle Parameter

| Parameter | Bedeutung | Vorgabe |
|---|---|---|
| `title` | Titel im Kopf; `none`: Blankobogen ohne Kopf und Seitenzahlen | `none` |
| `subtitle` | Untertitel | `none` |
| `teacher`, `class`, `date` | Lehrkraft, Klasse oder Kurs, Datum (Texte) | `none` |
| `logo` | Logo links im Kopf, als Inhalt | `none` |
| `pattern` | Schreibfeld: `"squares"` (kariert) oder `"lines"` (liniert) | `"squares"` |
| `grid-size` | Kantenlänge eines Kästchens bei `"squares"` | `0.5cm` |
| `line-height` | Zeilenabstand bei `"lines"` | `8mm` |
| `correction-margin` | Breite des Korrekturrands | `5cm` |
| `correction-margin-side` | Lage des Rands: `"outside"` (Blattrand) oder `"inside"` (Falz) | `"outside"` |
| `correction-margin-blank` | Rand bleibt weiß; `false`: Muster läuft durch, eine Linie grenzt ihn ab | `true` |
| `correction-margin-stroke` | diese Linie | rot, `1pt` |
| `continuation` | Folgebogen: kleinerer Kopf ohne „Ergebnis:“ und Note | `false` |
| `points-table` | Folgebogen: Platz für die Punktetabelle | `true` |
| `proposal` | Folgebogen: Beschriftung rechts in der Namenszeile | `none` |
| `results` | Zeilen der CSV-Datei; ohne `overprint` entsteht je Schülerzeile ein leerer Bogen | `()` |
| `overprint` | Ergebnisdruck auf die beschriebenen Bögen | `false` |
| `overprint-name` | Ergebnisdruck: Name klein über „Name:“ | `false` |
| `points-table-preprinted` | Ergebnisdruck: Die Tabelle mit den möglichen Punkten steht schon auf dem Bogen, nur die erreichten Punkte drucken | `false` |
| `offset` | Ergebnisdruck: Verschiebung `(dx: …, dy: …)` | `(dx: 0cm, dy: 0cm)` |
| `stage` | Notenschlüssel: `"sek-1"` oder `"sek-2"` | `"sek-2"` |
| `subtask-numbering` | Teilaufgaben in der Tabelle als Buchstaben (`"a)"`) oder Ziffern (`"1.1"`); in der Sek I immer Buchstaben | `"a)"` |

Unbekannte Parameter und ungültige Werte brechen mit einer deutschen Meldung ab,
die sagt, was zu ändern ist.

## Schriften

Der Bogen ist für die freie Schrift Source Sans 3 gesetzt. Ist sie nicht
installiert, nimmt Typst der Reihe nach Fira Sans, PT Sans und New Computer
Modern Sans. Das Paket liefert keine Schriften mit.

## Lizenz

MIT, siehe `LICENSE`.
