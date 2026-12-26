#import "@schule/random:0.0.1": *

// Definiert einen Zustand für die Liste der Wörter
#let iaword-list = state("iaword-list", ())

// Definiert einen Zähler zur Verfolgung der Wortpositionen
#let iaword-counter = counter("iaword-counter")

// Die gerade offenen Blöcke, der innerste zuletzt, und ihre fortlaufende Zahl.
// Ein Wort gehört zum innersten offenen Block; steht es außerhalb, bleibt es
// eine Lücke ohne Eintrag in einer Wortliste.
#let iaword-open = state("iaword-open", (count: 0, open: ()))

// Funktion zur Erstellung eines Wort-Elements
#let iaword(body) = {
  context {
    let block = iaword-open.get().open.last(default: none) // Innerster offener Block
    if block != none {
      iaword-list.update(words => {
        words.push((block, body)) // Fügt (Position, Wort) zur Liste hinzu
        words
      })
    }
  }
  box()[
    #move(dy: 4pt)[
      // Zeichnet eine Linie unter dem Wort basierend auf der Wortbreite
      #context line(length: measure(body).width + 3em, stroke: 0.5pt + luma(130))
    ]

    // TODO: Option zum Anzeigen der Lösung hinzufügen
    // #place(center, dy: -8pt, body)
  ]
}

// Funktion zum Einfügen eines Wortes mit Anpassungsoptionen
#let insert-a-word(hide-words: false, line-spacing: 1.5em, item-spacing: 1em, body) = {
  // Definiert eine Farbpalette für die Wort-Boxen
  let colors = (
    rgb("#B3D4EC"), // Hellblau
    rgb("#D5E3B5"), // Hellgrün
    rgb("#EEAA95"), // Hellrot/Orange
    rgb("#FAD3AD"), // Aprikose
    rgb("#CBADC8"), // Hellviolett
    rgb("#FFE3A8"), // Hellgelb
  )

  context {
    let position = iaword-counter.get().at(0) // Aktuelle Zählerposition
    // Filtert Wörter, die zur nächsten Position gehören
    let words = iaword-list.final().filter(word => word.at(0) == position + 1)

    if not hide-words and words.len() > 0 {
      let shuffled = shuffle(words, position) // Zufällige Reihenfolge der Wörter
      let shuffled-colors = shuffle(colors, position) // Zufällige Reihenfolge der Farben

      align(
        center,
        // Erstellt eine Box für jedes Wort mit zugewiesener Farbe
        for (index, word) in shuffled.enumerate() {
          h(item-spacing / 2)
          box(
            fill: shuffled-colors.at(calc.rem(index, colors.len())), // Farbe aus Palette
            inset: 8pt, // Innenabstand
            radius: 4pt, // Abgerundete Ecken
            [#word.at(1)], // Einfügtes Wort
          )
          h(item-spacing / 2)
        },
      )
    }

    iaword-counter.step() // Erhöht den Zähler für die nächste Position
  }
  iaword-open.update(all => (count: all.count + 1, open: all.open + (all.count + 1,)))

  set par(leading: line-spacing) // Setzt den Zeilenabstand für den Text
  body
  iaword-open.update(all => (count: all.count, open: all.open.slice(0, -1)))
}
