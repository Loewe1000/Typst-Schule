# mm-luecken

*Create fill-in-the-blank texts with a shuffled word bank.*

Mit mm-luecken setzen Sie Lückentexte für Arbeitsblätter und Klassenarbeiten:
Sie markieren im Text die gesuchten Wörter, das Paket macht daraus Lücken und
zeigt die Wörter in gemischter Reihenfolge als bunte Wortkästen darüber. Die
Mischung ist bei jedem Lauf gleich, Ihr Blatt ändert sich also nicht von
selbst. Eine Lösungsfassung mit den Wörtern in den Lücken gibt es per Option.

![Lückentext mit drei bunten Wortkästen (Pferd, Katze, Hund) über einem Satz mit drei leeren Lücken](assets/bild-1.png)

## Schnellstart

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword

#insert-a-word[
  Der #iaword[Hund] bellt. Die #iaword[Katze] miaut. Das #iaword[Pferd] wiehert.
]
```

`insert-a-word[…]` setzt den ganzen Lückentext, `iaword[Wort]` markiert ein
Wort, das zur Lücke werden soll. Auch Formeln sind als Lückenwort möglich.

## Weitere Beispiele

### Gleich breite Lücken, weiter Abstand

Mit `uniform-blanks: true` sind alle Lücken so breit wie das längste Wort,
sodass die Länge der Linie nichts verrät. `spacing` steuert den Abstand
zwischen den Wortkästen.

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword

#insert-a-word(spacing: 2em, uniform-blanks: true)[
  Der #iaword[Widerstand] eines Leiters ist #iaword[proportional] zu seiner
  #iaword[Länge].
]
```

![Wortbank mit drei Wörtern über einem Satz mit drei gleich langen Lücken](assets/bild-2.png)

### Lösungsfassung ohne Wortbank

Mit `solutions: true` steht das Wort rot in der Lücke, mit
`word-bank: false` entfällt die Wortbank.

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword

#insert-a-word(word-bank: false, solutions: true)[
  Licht breitet sich #iaword[geradlinig] aus.
]
```

![Satz, in dessen Lücke das Wort geradlinig in Rot eingetragen ist, ohne Wortbank](assets/bild-3.png)

### Mehrere Fassungen in einer Datei

`reset-iaword()` beginnt die Zählung der Lückentexte neu. So werden die Wörter
in einer zweiten Fassung wieder genauso gemischt wie am Anfang des Dokuments.

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word[Der #iaword[Hund] bellt.]

#reset-iaword()

#insert-a-word[Der #iaword[Hund] bellt.]
```

## Funktionen und Optionen

| Funktion / Option | Bedeutung | Vorgabe |
|---|---|---|
| `insert-a-word[…]` | setzt den Lückentext mit Wortbank | |
| `iaword[Wort]` | markiert ein Wort als Lücke (im Text von `insert-a-word`) | |
| `reset-iaword()` | beginnt die Mischung neu, etwa für eine zweite Fassung | |
| `word-bank` | Wortkästen über dem Text zeigen | `true` |
| `leading` | Zeilenabstand im Text | `1.5em` |
| `spacing` | Abstand zwischen den Wortkästen | `1em` |
| `uniform-blanks` | alle Lücken so breit wie das längste Wort | `false` |
| `solutions` | Wörter in den Lücken zeigen: `true`, `false` oder `auto` | `auto` |

Bei `solutions: auto` bleiben die Lücken leer, solange das Dokument keine
Lösungen einschaltet; `false` erzwingt leere Lücken.

## Schriften

Das Paket bringt keine Schriften mit und verwendet die Schrift Ihres
Dokuments. Wenn Sie in Ihrem Dokument Schriften wählen, die auf Ihrem Rechner
fehlen, meldet Typst „unknown font family". Das ist harmlos: Typst nimmt dann
eine andere Schrift.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
