// mm-sitzplan: doppelte Namen in einer selbst gebauten Liste.
// fehler: mm-sitzplan.sitzordnung: doppelte Namen in der Wunschliste: A
#import "@preview/mm-sitzplan:0.5.0": *
#sitzordnung("TTT", (students: ((name: "A", wishes: ("B",)), (name: "A"), (name: "B")))).points
