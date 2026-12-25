// mathematik 0.5.0: Quader, Netz und Pyramide mit allen Beschriftungen.
// erwartet: 2,5
// erwartet: Boden
// erwartet: Seitenkante
#import "@schule/mathematik:0.5.0": *

#quader(4, 3, 2)
#quader(3, 2, 2, labels: (c: 2.5), diagonals: ("face", "space"), corners: true, fill: blue)
#quader(1, 1, 1, hidden: false, labels: none, unit: 5mm)
#netz(3, 2, 1, faces: (none, [Boden], none, none, none, none), fill: green)
#netz(((0, 1, 0, 0), (1, [A], 1, 1), (0, 1, 0, 0)), unit: 7mm)
#pyramide(3, 3)
#pyramide(3, 4, labels: (a: auto, h: auto, hs: $h_s$, s: [Seitenkante], d: $d$), corners: true, fill: yellow)
#pyramide(4, 2, 3)
