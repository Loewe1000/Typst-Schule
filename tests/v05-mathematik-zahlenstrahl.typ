// mathematik 0.5.0: Zahlenstrahl mit Marken, Kästchen, Sprüngen und eigenen Zahlen.
// erwartet: Marke A
// erwartet: Kasten
// erwartet: −5
// erwartet: 0,5
// nicht: 777
#import "@schule/mathematik:0.5.0": *

#zahlenstrahl(marks: (2, (at: 3, body: [Marke A]), (at: 7.5, body: [B], accent: blue)))

#zahlenstrahl(domain: (0, 100), step: (50, 10), blanks: (20, (at: 50, body: [Kasten])))

#zahlenstrahl(domain: (-5, 5), arrows: ((from: -2, to: 3, body: $+5$), (from: 3, to: 2)))

#zahlenstrahl(domain: (0, 1), step: (0.5, 0.1), width: 8cm)

#zahlenstrahl(domain: (0, 2), step: 0.25, numbers: n => $#(4 * n) / 4$)

#zahlenstrahl(domain: (770, 780), numbers: (770, 780))
