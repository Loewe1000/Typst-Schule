// typlace 0.0.2: mehr als drei Stufen kann das Plugin nicht.
// fehler: typlace: stufen hat 4 Werte, das Plugin rechnet mit höchstens drei.
#import "@schule/typlace:0.0.2": *
#let l = wunschliste("A||B|C|D|E\nB||\nC||\nD||\nE||", max-wuensche: 4)
#sitzordnung("11111", l, gewichte: (stufen: (1.0, 0.7, 0.45, 0.0))).punkte
