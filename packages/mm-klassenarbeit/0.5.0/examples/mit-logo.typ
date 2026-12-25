#import "@preview/mm-klassenarbeit:0.5.0": *

// Ein eigenes Logo ist ein Inhalt, zum Beispiel `image("logo.svg")`.
// Hier steht ein einfaches Quadrat an seiner Stelle.
#show: klassenarbeit.with(
  title: [Test Nr. 1],
  subtitle: [Lineare Funktionen],
  logo: box(width: 1cm, height: 1cm, fill: luma(190), radius: 2pt),
  class: [8b],
  date: [10.11.2026],
  teacher: [MU],
  student: "Mia Muster",
  info-table: (([Hilfsmittel], [Taschenrechner]), ([Zeit], [45 Minuten])),
  points: "tasks",
  name-repeat: true,
  answer-sheets: (pattern: "lines"),
  preview-variant: "answer-sheets",
)

#aufgabe(title: [Geraden])[
  Eine Gerade geht durch $A(0|1)$ und $B(2|5)$. Bestimme ihre Gleichung.
  #erwartung(4)[Steigung und $y$-Achsenabschnitt bestimmt]
  #loesung[$y = 2x + 1$]
]
