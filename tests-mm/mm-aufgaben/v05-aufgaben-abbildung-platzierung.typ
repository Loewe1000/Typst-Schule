// set figure(placement: auto) im Dokument verschiebt Aufgaben nicht; der Titel steht auch mehrzeilig links.
// erwartet: Reihenfolge: true
// erwartet: Links: true
#import "@preview/mm-aufgaben:0.5.0": *
#set page(paper: "a6")
#set figure(placement: auto)
#aufgabe(title: [#metadata(0) <t> Ein sehr langer Titel, der sicher über mehrere Zeilen geht, weil er so lang ist])[
  Text <x> #teilaufgabe[erste #metadata(0) <y>]
]
#context [
  Reihenfolge: #(locate(<x>).position().y < locate(<y>).position().y)
  Links: #(calc.abs((locate(<t>).position().x - 72pt).pt()) < 72)
]
