// solutions: "only": Ein Seitenumbruch im Aufgabentext bricht nicht ab, eine Summe ohne Aufgabe erscheint nicht.
// erwartet: LOES
// nicht: BE
#import "@preview/mm-aufgaben:0.5.0": *
#set-options(solutions: "only", points: "all", points-total: false)
#aufgabe[A #pagebreak() B #erwartung(2)[x] #loesung[LOES]]
