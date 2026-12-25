# mm-lernkarten

Print flashcards, eight per page, with the answers on the back (A4 and US Letter).

Lernkarten zum Ausdrucken: acht Karten je Seite (2 Spalten, 4 Zeilen). Auf einer
Seite stehen die Fragen, auf der nächsten die Antworten. Beidseitig gedruckt
(Wenden an der langen Kante) liegt jede Antwort hinter ihrer Frage. Für A4 und
US-Letter.

## Verwendung

```typ
#import "@preview/mm-lernkarten:0.5.0": card, show-cards

#set page(paper: "a4", margin: 0pt)

#card(header: [Physik], footer: [Kinematik])[Einheit der Geschwindigkeit?][
  $[v] = "m/s"$
]
#card(header: [Physik], footer: [Dynamik])[Einheit der Kraft?][
  $[F] = "N"$
]

#show-cards()
```

| Funktion | Zweck |
|---|---|
| `card(header: none, footer: none)[Frage][Antwort]` | legt eine Karte an |
| `show-cards(paper: "a4")` | setzt alle Karten als Druckbögen; `paper: "us-letter"` für US-Letter |

Als Vorlage:

```
typst init @preview/mm-lernkarten:0.5.0
```

## US-Letter

```typ
#import "@preview/mm-lernkarten:0.5.0": card, show-cards

#set page(paper: "us-letter", margin: 0pt)

#card(header: [Math], footer: [Algebra])[Binomial formula $(a+b)^2$?][
  $a^2 + 2 a b + b^2$
]

#show-cards(paper: "us-letter")
```

## Schriften

Das Paket bringt keine Schriften mit und nutzt die Standardschrift von Typst.
Eigene Schriften setzt du wie gewohnt mit `#set text(font: "...")`.

## Lizenz

MIT-0, siehe `LICENSE`.
