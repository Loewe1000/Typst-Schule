// Mit eigener Punktevorlage steht im Erwartungshorizont „Punkte“ statt „BE“.
// erwartet: Inhalt Punkte
// nicht: BE
#import "@preview/mm-aufgaben:0.5.0": *
#set-options(points: "all", points-format: p => [#p P])
#aufgabe[A #erwartung(2)[x]]
#show-expectations()
