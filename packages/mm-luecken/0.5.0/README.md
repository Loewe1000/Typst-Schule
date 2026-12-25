# mm-luecken

*Fill-in-the-blank texts with a shuffled word bank for worksheets.*

Setzt Lückentexte mit Wortbank: Die im Text markierten Wörter werden zu
Lücken und erscheinen in gemischter Reihenfolge als farbige Wortkästen über
dem Text. Die Mischung hängt nur von der Nummer des Lückentextes im Dokument
ab, ist also bei jedem Lauf gleich.

## Verwendung

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword

#insert-a-word[
  Der #iaword[Hund] bellt. Die #iaword[Katze] miaut.
]
```

`insert-a-word[…]` setzt den Block, `iaword[Wort]` markiert ein Wort.

Parameter von `insert-a-word`:

| Parameter | Bedeutung | Vorgabe |
|---|---|---|
| `word-bank` | Wortkästen über dem Text zeigen | `true` |
| `leading` | Zeilenabstand im Text | `1.5em` |
| `spacing` | Abstand zwischen den Wortkästen | `1em` |
| `uniform-blanks` | alle Lücken so breit wie das längste Wort | `false` |
| `solutions` | Lösungen in den Lücken: `auto`, `true`, `false` | `auto` |

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword

#insert-a-word(spacing: 3em, uniform-blanks: true)[
  Der #iaword[Widerstand] eines Leiters ist #iaword[proportional] zu seiner
  #iaword[Länge].
]
```

## Lösungen

Standardmäßig bleiben die Lücken leer. Mit `solutions: true` steht das Wort
rot in der Lücke, `solutions: false` erzwingt leere Lücken:

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword

#insert-a-word(word-bank: false, solutions: true)[
  Licht breitet sich #iaword[geradlinig] aus.
]
```

Mit `solutions: auto` folgt der Block der Lösungsoption des Dokuments. Dafür
liest das Paket denselben Zustand wie `mm-aufgaben`
(`set-options(solutions: "in-place")` o. ä.); ohne `mm-aufgaben` im Dokument
sind die Lösungen aus. Das Paket hängt von `mm-aufgaben` nicht ab.

`reset-iaword()` beginnt die Zählung der Lückentexte neu, zum Beispiel für
mehrere Fassungen in einer Datei.

## Schriften

Das Paket bringt keine Schriften mit und setzt die Dokumentschrift ein.

## Lizenz

MIT, siehe `LICENSE`.
