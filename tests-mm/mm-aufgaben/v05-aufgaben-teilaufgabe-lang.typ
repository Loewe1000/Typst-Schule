// Eine Teilaufgabe, die länger als die Seite ist, bricht um und verliert nichts; die Überschrift bleibt bei ihr.
// erwartet: Zeile 0$
// erwartet: Zeile 39
// erwartet: ENDE
// erwartet: Seiten: 2
#import "@preview/mm-aufgaben:0.5.0": *
#set page(paper: "a6")
#aufgabe(title: [Lang])[#teilaufgabe[#for i in range(40) [Zeile #i \ ] ENDE]]
#context [Seiten: #counter(page).final().first()]
