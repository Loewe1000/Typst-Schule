// Umformungen und Zahlenstrahl, von Klasse 5 bis 9.
#import "@schule/mathematik:0.5.0": umformung, zahlenstrahl

#set page(paper: "a4", margin: 1.8cm)
#set text(lang: "de")
#set heading(numbering: "1.")

= Gleichung und Ungleichung

#grid(
  columns: (1fr, 1fr, 1fr),
  umformung(
    ($5x - 3 = 2x + 9$, $-2x$),
    ($3x - 3 = 9$, $+3$),
    ($3x = 12$, $:3$),
    $x = 4$,
  ),
  umformung(
    ($x/2 + 1/3 <= 2$, $dot 6$),
    ($3x + 2 <= 12$, $-2$),
    ($3x <= 10$, $:3$),
    $x <= 10/3$,
  ),
  umformung(
    ($2(x + 1) = 2x$, [Klammer auflösen]),
    ($2x + 2 = 2x$, $-2x$),
    $2 = 0$,
    [keine Lösung],
  ),
)

= Zahlen ablesen

#zahlenstrahl(
  domain: (0, 50),
  step: (10, 2),
  marks: ((at: 8, body: [A]), (at: 24, body: [B]), (at: 42, body: [C])),
)

= Zahlen eintragen

#zahlenstrahl(domain: (0, 1000), step: (500, 100), blanks: (200, 700, 900))

= Rechnen mit negativen Zahlen

#zahlenstrahl(
  domain: (-6, 6),
  arrows: ((from: -4, to: 3, body: $+7$), (from: 3, to: -1, body: $-4$, accent: blue)),
)

= Brüche und Dezimalzahlen

#zahlenstrahl(domain: (0, 2), step: 0.25, numbers: n => $#(4 * n) / 4$)

#zahlenstrahl(domain: (0, 1), step: (0.5, 0.1), marks: ((at: 0.3, body: $0","3$),))
