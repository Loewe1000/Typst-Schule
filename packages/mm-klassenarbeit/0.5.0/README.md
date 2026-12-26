# mm-klassenarbeit

Typeset exams and tests with solutions and answer sheets.

Vorlage für Klassenarbeiten, Klausuren und Tests. Sie baut auf `mm-arbeitsblatt` auf und ergänzt:

- den Kopf mit Titel, Datum, Klasse und Lehrkraft, optional mit Logo, dazu Namensfeld und Info-Tabelle
- „Seite x von y“
- den Erwartungshorizont aus allen `erwartung(…)` der Arbeit
- ein Lösungsdokument und, auf Wunsch, Klausurbögen aus derselben Quelle

Der Baustein heißt deutsch (`klassenarbeit`), alles in den Klammern ist englisch.

## Import

```typ
#import "@preview/mm-klassenarbeit:0.5.0": *
```

Damit stehen auch die Namen aus `mm-arbeitsblatt` bereit (`aufgabe`, `teilaufgabe`, `loesung`, `erwartung`, `material`, `luecke`, `kariert` …). Fachbausteine (Mathematik, Physik, Informatik, Energie) gehören nicht dazu; wer sie braucht, importiert `mm-mathe`, `mm-physik`, `mm-informatik` oder `mm-energie` selbst.

Als Vorlage:

```
typst init @preview/mm-klassenarbeit:0.5.0
```

## Beispiel

```typ
#import "@preview/mm-klassenarbeit:0.5.0": *

#show: klassenarbeit.with(
  title: [Klassenarbeit Nr. 2],
  subtitle: [Quadratische Funktionen],
  class: [9a],
  date: [15.03.2026],
  teacher: [MU],
  points: "all",
  expectations: (achieved: true),
)

#aufgabe(title: [Nullstellen])[
  #teilaufgabe[
    Bestimme die Nullstellen von $f(x) = x^2 - 5x + 6$.
    #erwartung(3)[beide Nullstellen berechnet]
    #loesung[$x_1 = 2$, $x_2 = 3$]
  ]
]
```

## Logo

Es ist kein Logo eingebaut (`logo: none`). Ein eigenes Logo übergibst du als Inhalt, nicht als Dateinamen:

```typ
#import "@preview/mm-klassenarbeit:0.5.0": *

#show: klassenarbeit.with(
  title: [Test Nr. 1],
  subtitle: [Lineare Funktionen],
  logo: box(width: 1cm, height: 1cm, fill: luma(190)), // zum Beispiel image("logo.svg")
  class: [8b],
  date: [10.11.2026],
)

#aufgabe(title: [Geraden])[
  Bestimme die Gleichung der Geraden durch $A(0|1)$ und $B(2|5)$.
]
```

## Erwartungshorizont

Mit `expectations: true` (oder Einstellungen wie `(achieved: true)`) steht der Erwartungshorizont auf einer eigenen Seite am Ende, sofern die Arbeit `erwartung(…)` enthält. Im Bündel kommt er nur ins Lösungsdokument. Ein gewöhnliches `typst compile` hängt ihn an die Arbeit an; für den Druck der Schülerfassung nimmst du das Bündel oder `expectations: false`.

## Mehrere Dateien aus einer Quelle

```bash
typst compile --features bundle --format bundle ka.typ ausgabe/
```

erzeugt `Klassenarbeit Nr. 2.pdf`, `Klassenarbeit Nr. 2 - Lösung.pdf` und, mit `answer-sheets: true`, `Klassenarbeit Nr. 2 - Klausurbögen.pdf`. Der Name ist der Titel; Zeichen, die in Dateinamen stören, werden ersetzt (`Test 1/2` → `Test 1-2`). Einen eigenen Namen setzt `filename:`. Ein gewöhnliches `typst compile` erzeugt ein Dokument; `preview-variant` wählt, welches (`"print"`, `"solutions"`, `"answer-sheets"`).

## Schriften

Das Paket bringt keine Schriften mit. Die Vorgabe ist Source Sans 3; dahinter stehen die offenen Ersatzschriften PT Sans, Fira Sans, New Computer Modern Sans und DejaVu Sans. Ist keine installiert, nimmt Typst eine eingebaute Schrift, und das Blatt bleibt lesbar. Typst meldet dann Warnungen der Art „unknown font family“; sie sind harmlos und verschwinden, sobald die Schriften installiert sind (PT Sans und Fira Sans gibt es bei Google Fonts). Mit `font:` und `math-font:` setzt du eigene Schriften.

## Umstieg von älteren Versionen

Alte Parameter und Werte brechen mit einer Meldung ab, die den neuen nennt, zum Beispiel ``mm-klassenarbeit.klassenarbeit: `erwartungen` heißt jetzt `expectations` ``. `logo: auto` und Logo-Namen als Text gibt es nicht mehr.

## Abhängigkeiten

- `@preview/mm-arbeitsblatt:0.5.0` (Seite, Schrift, Themes, Kästen, Helfer)
- `@preview/mm-aufgaben:0.5.0` (Aufgaben, Lösungen, Erwartungshorizont)
- `@preview/mm-klausurbogen:0.5.0` (Klausurbögen)

## Lizenz

MIT-0, siehe `LICENSE`.
