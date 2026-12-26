#import "@preview/mm-mathe:0.5.0": *
#set page(width: 14cm, height: auto, margin: 10pt, fill: white)
#set text(lang: "de")

#let sb = steckbrief("f(0)=2", "f'(0)=0", "f(2)=0", "f'(2)=0")
#grid(
  columns: (1fr, 1fr),
  align: horizon,
  [Ansatz #sb.ansatz #v(2mm) #sb.system #v(2mm) Ergebnis #sb.math],
  align(right, umformung(($3x + 2 = 11$, $-2$), ($3x = 9$, $:3$), $x = 3$)),
)
