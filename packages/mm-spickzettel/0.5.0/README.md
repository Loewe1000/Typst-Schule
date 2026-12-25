# mm-spickzettel

*Cheat sheets and summaries as a grid of colored topic boxes.*

Zusammenfassungen und Spickzettel im Raster: eine Seite (in der Vorgabe A3
quer) mit farbigen Themenboxen, Abschnitten und Zellen. Vier Farbthemen sind
dabei; ein Lernmodus blendet die Inhalte aus, sodass ein Blatt zum Ausfüllen
entsteht.

## Installation

```typ
#import "@preview/mm-spickzettel:0.5.0": *
```

## Beispiel

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Physik – Mechanik], theme: "modern-blue")

#beside[
  #topic(title: [Kinematik])[
    #section[Gleichförmige Bewegung]
    #cell[$s = v dot t$]
  ]
][
  #topic(title: [Dynamik])[
    #cell-columns[
      #cell(title: [Kraft])[$F = m dot a$]
    ][
      #cell(title: [Impuls])[$p = m dot v$]
    ]
  ]
]
```

## Lernmodus

Mit `visible: false` blendet `summify` die Inhalte aller Zellen aus. So
entsteht aus demselben Quelltext ein Blatt zum Ausfüllen.

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Übung], visible: false)

#topic(title: [Dynamik])[
  #cell(title: [Kraft])[$F = m dot a$]
]
```

## Schriften

Das Paket bringt keine Schriften mit und nutzt die Standardschrift von Typst.
Eigene Schriften lassen sich wie üblich mit `#set text(font: "…")` wählen.

## Lizenz

MIT, siehe `LICENSE`.
