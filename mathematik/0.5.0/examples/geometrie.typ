// Dreiecke, eigene Figuren mit Winkeln, Körper und Netze.
#import "@schule/mathematik:0.5.0": dreieck, netz, pyramide, quader, rechter-winkel, winkelbogen
#import "@preview/cetz:0.4.2"

#set page(paper: "a4", margin: 1.8cm)
#set text(lang: "de")
#set heading(numbering: "1.")

= Rechtwinkliges Dreieck, Planfigur und Höhe

#grid(
  columns: (1fr, 1fr, 1fr),
  align: center + bottom,
  dreieck(a: 3, b: 4, gamma: 90deg, sides: (a: [3 cm], b: [4 cm], c: $c$), unit: 0.9cm),
  dreieck(c: 4, alpha: 50deg, beta: 65deg, sides: (c: [4 cm]), angles: (alpha: [50°], beta: [65°])),
  dreieck(a: 3.6, b: 3, c: 4.2, altitudes: (c: $h_c$), fill: blue.lighten(88%)),
)

= Eigene Figur: Baumhöhe mit dem Strahlensatz

#cetz.canvas({
  import cetz.draw: content, line
  dreieck((0, 0), (9, 0), (9, 4.5), canvas: false, sides: (a: $h$), corners: ($A$, $B$, $C$))
  line((3, 0), (3, 1.5), stroke: 1.2pt)
  rechter-winkel((0, 0), (3, 0), (3, 1.5))
  winkelbogen((9, 0), (0, 0), (9, 4.5), body: $alpha$, fill: yellow.lighten(60%))
  content((3.35, 0.7), [Stab])
})

= Quader und Pyramide

#grid(
  columns: (1fr, 1fr, 1fr),
  align: center + bottom,
  quader(3, 2, 2, labels: (a: [6 cm], b: [4 cm], c: [4 cm]), fill: green),
  quader(3, 2, 2, corners: true, labels: none, diagonals: ("face", "space")),
  pyramide(3, 3.4, labels: (a: $a$, h: $h$, hs: $h_s$)),
)

= Welche Netze ergeben einen Würfel?

#grid(
  columns: (1fr, 1fr, 1fr),
  align: center + horizon,
  netz(((0, 1, 0, 0), (1, 1, 1, 1), (0, 1, 0, 0)), unit: 8mm),
  netz(((1, 1, 0, 0), (0, 1, 1, 0), (0, 0, 1, 1)), unit: 8mm),
  netz(((1, 1, 1), (1, 1, 1)), unit: 8mm),
)

= Netz eines Quaders

#netz(4, 2, 1.5, labels: (a: [8 cm], b: [4 cm], c: [3 cm]), fill: orange, unit: 8mm)
