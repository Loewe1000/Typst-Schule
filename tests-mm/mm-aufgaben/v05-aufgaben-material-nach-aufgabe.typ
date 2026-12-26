// Material hinter der Aufgabe erscheint an Ort und Stelle, einmal, ohne leere Seite am Ende.
// erwartet: Material zu Aufgabe 1
// erwartet: MATERIAL
// erwartet: Seiten 2, einmal: 1
#import "@preview/mm-aufgaben:0.5.0": *
#set page(paper: "a6", footer: context [Seiten #counter(page).final().first(), einmal: #query(<m>).len()])
#aufgabe(title: [Textanalyse])[Analysiere den Text.]
#material(caption: [Auszug])[MATERIAL #metadata(1) <m>]
