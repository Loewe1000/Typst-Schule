// Eine zu breite Punktetabelle wird zwischen Aufgaben geteilt, die Summe steht einmal in der letzten.
// erwartet: Tabellen: 2
// erwartet: 48$
#import "@preview/mm-aufgaben:0.5.0": *
#for k in range(6) { aufgabe[#teilaufgaben(items: range(4).map(i => [x #erwartung(2)[P]]))] }
#show-points-table()
#context [Tabellen: #query(table).filter(t => t.columns.len() > 4).len()]
