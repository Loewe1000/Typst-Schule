#import "@preview/mm-mathe:0.5.0": *
#set page(width: 14cm, height: auto, margin: 10pt, fill: white)
#set text(lang: "de")

#align(center, graphen(
  $x^2 - 2$,
  (term: $0,5 x + 1$, accent: red, labels: ((x: 2, body: $g$),)),
  domain: (x: (-3, 3), y: (-3, 5)),
  areas: ((between: ($x^2 - 2$, $0,5 x + 1$), domain: "intersections"),),
  marks: ((at: (0, -2), body: [$S$], position: "bottom-right"),),
))
