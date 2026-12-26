// solutions: "only" zeigt von selbst alle Lösungen, auch die der letzten Aufgabe und dahinter, jede einmal.
// erwartet: Einmal: 1 1 1 1
#import "@preview/mm-aufgaben:0.5.0": *
#set-options(solutions: "only")
#let m(n) = [LOES#n #metadata(n) <m>]
#aufgabe[A #loesung(m(1))]
#aufgabe[B #loesung(m(2))]
#teilaufgabe[C #loesung(m(3))]
#loesung(m(4))
#context [Einmal: #(1, 2, 3, 4).map(n => str(query(<m>).filter(e => e.value == n).len())).join(" ")]
