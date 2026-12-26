// Ein Titel mit Zahl davor ist Text und keine Teilaufgabe; die erste
// Teilaufgabe heißt a).
// erwartet: 2\. Übungsblatt 5\. Klasse
// erwartet: 1: 3\. Teil
// erwartet: a\) eins
// erwartet: b\) zwei
// nicht: a\) Übungsblatt|a\) Teil|c\)
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [2. Übungsblatt], class: [5. Klasse])
#aufgabe(title: [3. Teil])[
  + eins
  + zwei
]
