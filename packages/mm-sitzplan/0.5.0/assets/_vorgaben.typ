// Gemeinsame Angaben für die README-Bilder.
#import "@preview/mm-sitzplan:0.5.0": *
#let blatt(breite, body) = {
  set page(width: breite, height: auto, margin: 6mm, fill: white)
  set text(font: ("Source Sans 3", "Fira Sans", "New Computer Modern Sans"), lang: "de", size: 11pt)
  body
}
#let plan = sitzordnung(
  "
  11.22.33
  11.22.33
  ........
  44.55.66
  44.55.66
  ........
  ...PP...",
  read("../examples/wuensche.csv"),
  seed: 42,
  constraints: (
    must-front: ("Eva Lang",),
    apart: (("Max Klein", "Moritz Groß"),),
    together: (("Ida Berg", "Jonas Kern"),),
  ),
)
