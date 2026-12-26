// solutions: "only" mit show-solutions(): nichts doppelt, nichts fehlt, auch über reset-tasks() hinweg.
// erwartet: Einmal: 1 1 1
// nicht: Aufgabentext
#import "@preview/mm-aufgaben:0.5.0": *
#set-options(solutions: "only")
#let m(n) = [LOES#n #metadata(n) <m>]
#aufgabe[Aufgabentext #loesung(m(1))]
#aufgabe[Aufgabentext #loesung(m(2))]
#show-solutions()
#show-solutions()
#reset-tasks()
#aufgabe[Aufgabentext #loesung(m(3))]
#context [Einmal: #(1, 2, 3).map(n => str(query(<m>).filter(e => e.value == n).len())).join(" ")]
