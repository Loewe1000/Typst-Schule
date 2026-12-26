// solutions: "only" mit show-solutions() zwischen den Aufgaben: jede Lösung genau einmal.
// erwartet: Einmal: 1 1 1
#import "@preview/mm-aufgaben:0.5.0": *
#set-options(solutions: "only")
#let m(n) = [LOES#n #metadata(n) <m>]
#aufgabe[A #loesung(m(1))]
#show-solutions()
#aufgabe[B #loesung(m(2))]
#aufgabe[C #loesung(m(3))]
#context [Einmal: #(1, 2, 3).map(n => str(query(<m>).filter(e => e.value == n).len())).join(" ")]
