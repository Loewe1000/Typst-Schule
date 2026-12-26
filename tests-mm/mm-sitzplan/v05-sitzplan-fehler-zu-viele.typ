// mm-sitzplan: zu viele Kinder werden auch bei einer fertigen Liste gemeldet.
// fehler: mm-sitzplan.sitzordnung: 3 Schüler, aber nur 2 Sitzplätze im Layout
#import "@preview/mm-sitzplan:0.5.0": *
#sitzordnung("TT", wunschliste("A||B\nB||\nC||")).points
