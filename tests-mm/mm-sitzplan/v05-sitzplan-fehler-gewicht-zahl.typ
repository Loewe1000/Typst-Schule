// mm-sitzplan: `ranks` braucht eine Liste.
// fehler: mm-sitzplan.sitzordnung: `ranks` erwartet eine Liste, bekam `1.0` (float)
#import "@preview/mm-sitzplan:0.5.0": *
#sitzordnung("TT", "A||B\nB||", weights: (ranks: 1.0)).points
