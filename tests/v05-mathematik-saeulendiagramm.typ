// mathematik 0.5.0: Säulendiagramm mit leerem Platz, Werten, mehreren Reihen.
// erwartet: Haustiere der 5b
// erwartet: Fisch
// erwartet: 7,5
// erwartet: Klasse 5b
// erwartet: 1500
#import "@schule/mathematik:0.5.0": *

#saeulendiagramm(
  (("Hund", 10), ("Katze", 7.5), ("Fisch", none)),
  title: [Haustiere der 5b],
  labels: ([Tier], [Anzahl]),
  step: (2, 1),
  labeled: true,
)
#saeulendiagramm((("Mo", (3, 5)), ("Di", (none, 1.5))), legend: ([Klasse 5a], [Klasse 5b]), accents: (blue, red))
#saeulendiagramm((("A", 1200), ("B", 0)), column-width: 100%, max: 1500, width: 5cm, height: 3cm)
#saeulendiagramm((("A", none), ("B", none)), max: 10)
