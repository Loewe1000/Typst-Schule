// mm-sitzplan: negative Versuche liefen endlos.
// fehler: mm-sitzplan.sitzordnung: `attempts: −1` ist zu klein – mindestens 1 angeben
#import "@preview/mm-sitzplan:0.5.0": *
#sitzordnung("TT", "A||B\nB||", attempts: -1).points
