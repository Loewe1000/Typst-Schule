// mm-sitzplan: das Plugin kennt drei Stufen; mehr bei mehr als drei Wünschen
// würde nach anderen Gewichten suchen als bewerten.
// fehler: mm-sitzplan.sitzordnung: `tiers` hat 4 Werte, das Plugin rechnet mit höchstens drei
#import "@preview/mm-sitzplan:0.5.0": *
#let l = wunschliste("A||B|C|D|E\nB||\nC||\nD||\nE||", max-wishes: 4)
#sitzordnung("11111", l, weights: (tiers: (1.0, 0.7, 0.45, 0.0))).points
