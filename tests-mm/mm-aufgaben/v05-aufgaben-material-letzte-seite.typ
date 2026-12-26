// Material auf eigener Seite hinter der letzten Aufgabe lässt keine leere Seite zurück.
// erwartet: Seiten 2
// nicht: Seiten 3
#import "@preview/mm-aufgaben:0.5.0": *
#set page(paper: "a6", footer: context [Seiten #counter(page).final().first()])
#aufgabe[A #material(caption: [Q])[M]]
