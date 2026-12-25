// mathematik 0.5.0: Baum mit und ohne Wurzel, Stufennamen, mehreren Wegen.
// erwartet: 1\. Zug
// erwartet: 160
// erwartet: keine 6
#import "@schule/mathematik:0.5.0": *

#baumdiagramm(path: (("G", "R"), ("R", "G")), levels: ([1. Zug], [2. Zug]))[
  / $1/4$: G
    / $1/3$: G
    / $2/3$: R
  / $3/4$: R
    / $1/2$: G
    / $1/2$: R
]
#baumdiagramm(framed: true, path: (2, 1))[
  - 160
    / $1/4$: 40
      / : 10
      / : 30
    / $3/4$: 120
      / : 60
      / : 60
]
#baumdiagramm(direction: "right")[
  / $1/6$: 6
  / $5/6$: keine 6
    / $1/6$: 6
    / $5/6$: keine 6
]
