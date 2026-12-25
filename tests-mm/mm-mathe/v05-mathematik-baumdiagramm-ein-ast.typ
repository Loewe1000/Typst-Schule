// mm-mathe 0.5.0: nur ein Ast in einer Stufe. Er ist keine Wurzel, `path` findet ihn,
// und unter einem leeren Knoten wird er gezeichnet statt als Text gesetzt.
// erwartet: 0,25
// erwartet: 0,75
// erwartet: 0,2
// erwartet: 0,7
// erwartet: keine Wurzel: 1, 1
#import "@preview/mm-mathe:0.5.0": *
#import "/packages/mm-mathe/0.5.0/src/statistics.typ": read-tree, with-branches

#baumdiagramm[/ 0,25: G]
#baumdiagramm(path: ("G", "R"))[
  / 0,75: G
    / 0,5: R
]
#baumdiagramm(framed: true)[
  / 0,1:
    / 0,2: R
  / 0,9:
    / 0,3: R
    / 0,7:
]
#let nested = read-tree(with-branches([
  / 0,75:
    / 0,5: R
]))
keine Wurzel: #nested.children.len(), #nested.children.at(0).children.len()
