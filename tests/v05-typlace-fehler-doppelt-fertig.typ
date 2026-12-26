// typlace: doppelte Namen in einer selbst gebauten Liste.
// fehler: typlace.sitzordnung: doppelte Namen in der Wunschliste: A
#import "@schule/typlace:0.5.0": *
#sitzordnung("TTT", (students: ((name: "A", wishes: ("B",)), (name: "A"), (name: "B")))).points
