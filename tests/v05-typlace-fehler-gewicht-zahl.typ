// typlace: `ranks` braucht eine Liste.
// fehler: typlace.sitzordnung: `ranks` erwartet eine Liste, bekam `1.0` (float)
#import "@schule/typlace:0.5.0": *
#sitzordnung("TT", "A||B\nB||", weights: (ranks: 1.0)).points
