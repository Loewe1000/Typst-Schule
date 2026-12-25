#import "@preview/mm-klassenarbeit:0.5.0": *

#show: klassenarbeit.with(
  title: [Klassenarbeit Nr. 2],
  subtitle: [Quadratische Funktionen],
  class: [9a],
  date: [15.03.2026],
  teacher: [MU],
  points: "all",
  expectations: (achieved: true),
)

#aufgabe(title: [Nullstellen])[
  #teilaufgabe[
    Bestimme die Nullstellen von $f(x) = x^2 - 5x + 6$.
    #erwartung(3)[beide Nullstellen berechnet]
    #loesung[$x_1 = 2$, $x_2 = 3$]
  ]
  #teilaufgabe[
    Gib die Funktionsgleichung in Scheitelpunktform an.
    #erwartung(2)[Scheitelpunkt $S(2,5 | -0,25)$ bestimmt]
    #loesung[$f(x) = (x - 2,5)^2 - 0,25$]
  ]
]
