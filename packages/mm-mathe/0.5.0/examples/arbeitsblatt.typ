// Die Bausteine in einem Arbeitsblatt: Was in `lsg` steht, füllt Kästchen, Äste
// und Felder nur in der Lösung. Die Lösungsfassung zeigt hier das ausgefüllte Blatt.
// typst compile --features bundle --format bundle arbeitsblatt.typ .
#import "@preview/mm-arbeitsblatt:0.5.0": *
#import "@preview/mm-mathe:0.5.0": baumdiagramm, vierfeldertafel, zahlenstrahl

#show: arbeitsblatt.with(
  title: "Zahlen und Zufall",
  class: "Mathematik 8",
  shortcodes: none,
  variants: ("digital", "solutions"),
  variant-overrides: (solutions: (solutions: "in-place")),
)

// Kästchen für eine Wahrscheinlichkeit am Ast
#let feld(wert) = box(width: 7mm, height: 9mm, stroke: 0.5pt + gray, align(center + horizon, lsg(wert)))

#aufgabe[
  Trage die fehlenden Zahlen ein.

  #zahlenstrahl(
    domain: (0, 100),
    step: (50, 10),
    blanks: ((at: 20, body: lsg[20]), (at: 70, body: lsg[70])),
  )
]

#aufgabe[
  Im Beutel sind 3 gelbe und 5 rote Kugeln. Zwei werden ohne Zurücklegen gezogen. Ergänze die Wahrscheinlichkeiten.

  #baumdiagramm(levels: ([1. Zug], [2. Zug]), spacing: (14mm, 18mm))[
    / $3/8$: G
      / #feld($2/7$): G
      / #feld($5/7$): R
    / $5/8$: R
      / #feld($3/7$): G
      / $4/7$: R
  ]
]

#aufgabe[
  Ergänze die Vierfeldertafel.

  #vierfeldertafel(
    (12, lsg[8], 20),
    (lsg[18], 62, lsg[80]),
    (30, lsg[70], 100),
    row-labels: ([krank], [gesund]),
    column-labels: ([Test +], [Test −]),
  )
]
