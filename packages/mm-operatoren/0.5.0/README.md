# mm-operatoren

*Mark task verbs (operators) in exercises and print a list of their definitions.*

Markiert Operatoren im Aufgabentext (zum Beispiel „berechnen“, „skizzieren“)
und setzt die Operatorenliste: eine alphabetisch sortierte Tabelle der im
Dokument verwendeten Operatoren mit ihrer Definition. Das Paket bringt
Definitionen für Mathematik und Physik mit, auf Deutsch und Italienisch. Im
Text führt jeder markierte Operator als Link zu seiner Zeile in der Liste.

## Verwendung

```typ
#import "@preview/mm-operatoren:0.5.0": operator, operatoren-liste

#operator("berechnen", caption: [Berechne]) die Geschwindigkeit nach
$t = 5 "s"$.

#operator("skizzieren", caption: [Skizziere]) den Graphen.

#operatoren-liste(subject: "Physik")
```

`operator(name, caption: none, bold: auto)` nimmt den Namen des Operators, wie
er in der Liste steht (`"berechnen"`; Groß- und Kleinschreibung egal), und auf
Wunsch den Text, der im Satz stehen soll (`caption`). Ein Operator, den es im
gewählten Fach nicht gibt, ist ein Fehler mit Vorschlag.

`operatoren-liste(subject: "Mathe", language: "de", bold: false)` setzt die
Tabelle, normalerweise ans Ende des Dokuments:

| Parameter | Bedeutung | Vorgabe |
|---|---|---|
| `subject` | Fach: `"Mathe"` oder `"Physik"` | `"Mathe"` |
| `language` | Sprache der Definitionen: `"de"` oder `"it"` | `"de"` |
| `bold` | alle Operatoren im Fließtext fett setzen | `false` |

```typ
#import "@preview/mm-operatoren:0.5.0": operator, operatoren-liste

#operator("descrivere", caption: [Descrivi]) il grafico.

#operatoren-liste(subject: "Mathe", language: "it")
```

Mit `language: "it"` heißen auch die Operatoren italienisch (`"descrivere"`, `"calcolare"`).

Die Definitionen liegen als CSV-Dateien im Paket (`Mathe.csv`, `Physik.csv`,
`Mathe-it.csv`, `Physik-it.csv`); eigene Dateien aus dem Dokumentordner kann
das Paket nicht lesen.

## Schriften

Das Paket bringt keine Schriften mit und setzt die Dokumentschrift ein.

## Lizenz

MIT, siehe `LICENSE`.
