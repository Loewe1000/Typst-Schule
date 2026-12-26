#import "@preview/mm-mathe:0.5.0": *
#set page(width: 14cm, height: auto, margin: 10pt, fill: white)
#set text(lang: "de")

#grid(
  columns: (1fr, 1fr),
  align: center + horizon,
  dreieck(a: 3, b: 4, gamma: 90deg),
  kreisdiagramm((("Äpfel", 7), ("Birnen", 9), ("Kirschen", 4)), legend-position: "bottom", width: 4cm),
)
