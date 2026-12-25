// Säulendiagramme, Baumdiagramme und Vierfeldertafeln.
#import "@schule/mathematik:0.5.0": baumdiagramm, kreisdiagramm, saeulendiagramm, vierfeldertafel

#set page(paper: "a4", margin: 1.8cm)
#set text(lang: "de")
#set heading(numbering: "1.")

= Diagramm vervollständigen

Fisch: 4, Vogel: 5. Zeichne die fehlenden Säulen ein.

#saeulendiagramm(
  (("Hund", 9), ("Katze", 7), ("Fisch", none), ("Vogel", none), ("Pferd", 2)),
  title: [Haustiere der Klasse 5b],
  labels: (none, [Anzahl]),
  step: (2, 1),
  max: 10,
  width: 10cm,
)

= Zwei Klassen vergleichen

#grid(
  columns: 2,
  column-gutter: 1cm,
  align: horizon,
  saeulendiagramm(
    (("zu Fuß", (8, 5)), ("Rad", (12, 9)), ("Bus", (6, 13))),
    legend: ([8a], [8b]),
    labeled: true,
    width: 6cm,
    height: 4cm,
  ),
  kreisdiagramm((("zu Fuß", 25), ("Rad", 40), ("Bus", 35)), width: 3.2cm, legend-position: "bottom"),
)

#pagebreak()

= Ziehen ohne Zurücklegen

Beutel mit 3 gelben und 5 roten Kugeln, der Weg „erst gelb, dann rot“ ist hervorgehoben.

#baumdiagramm(path: ("G", "R"), levels: ([1. Zug], [2. Zug]), spacing: (12mm, 14mm))[
  / $3/8$: G
    / $2/7$: G
    / $5/7$: R
  / $5/8$: R
    / $3/7$: G
    / $4/7$: R
]

= Dasselbe mit Anzahlen

#baumdiagramm(framed: true)[
  - 560
    / $3/8$: 210
      / $2/7$: 60
      / $5/7$: 150
    / $5/8$: 350
      / $3/7$: 150
      / $4/7$: 200
]

= Vierfeldertafel ablesen und ausfüllen

#grid(
  columns: 2,
  column-gutter: 1cm,
  vierfeldertafel(
    (12, 8),
    (18, 62),
    row-labels: ([krank], [gesund]),
    column-labels: ([Test +], [Test −]),
    selected: ((1, 1),),
    column-width: 1.6cm,
  ),
  vierfeldertafel((0.12, none, 0.2), (none, none, none), (0.3, none, 1), column-width: 1.6cm),
)
