// typlace: negative Versuche liefen endlos.
// fehler: typlace.sitzordnung: `attempts: −1` ist zu klein – mindestens 1 angeben
#import "@schule/typlace:0.5.0": *
#sitzordnung("TT", "A||B\nB||", attempts: -1).points
