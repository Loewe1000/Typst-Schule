// Eine Teilaufgabe, die auf eine Seite passt, wird nicht geteilt.
// erwartet: Anfang Seite 2
// erwartet: Schluss Seite 2
#import "@preview/mm-aufgaben:0.5.0": *
#set page(paper: "a6")
#v(7cm)
#aufgabe[#teilaufgabe[Anfang Seite #context here().page() #v(5cm) Schluss Seite #context here().page()]]
