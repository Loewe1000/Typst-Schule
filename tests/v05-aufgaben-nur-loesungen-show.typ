// `show-solutions()` am Ende setzt im Lösungsblatt nichts doppelt
// erwartet: Anzahl 1 und 1$
#import "@schule/aufgaben:0.5.0": *
#set-options(solutions: "only")
#aufgabe[A #loesung[ERSTE #metadata(0) <eins>]]
#aufgabe[B #loesung[LETZTE #metadata(0) <zwei>]]
#show-solutions()
#context [Anzahl #query(<eins>).len() und #query(<zwei>).len()]
