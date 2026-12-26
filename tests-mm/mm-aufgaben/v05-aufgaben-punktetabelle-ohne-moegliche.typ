// possible: none: keine leere vierte Zeile.
// erwartet: Zeilen: 3
#import "@preview/mm-aufgaben:0.5.0": *
#aufgabe[#teilaufgabe[a #erwartung(2)[x]]]
#show-points-table(possible: none)
#context [Zeilen: #query(table).last().rows.len()]
