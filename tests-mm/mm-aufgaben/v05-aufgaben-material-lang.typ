// Material, das länger als die Seite ist, bricht um, verliert nichts und beginnt unter seiner Überschrift.
// erwartet: Zeile 39
// erwartet: ENDE
// erwartet: Quelle
// erwartet: Seiten 3
// nicht: Seiten 4
#import "@preview/mm-aufgaben:0.5.0": *
#set page(paper: "a6", footer: context [Seiten #counter(page).final().first()])
#aufgabe[A #material(caption: [Quelle])[#for i in range(40) [Zeile #i \ ] ENDE]]
