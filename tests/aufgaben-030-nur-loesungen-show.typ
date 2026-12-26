// `show-loesungen()` am Ende setzt im Lösungsblatt nichts doppelt
// erwartet: Anzahl 1 und 1$
#import "@schule/aufgaben:0.3.0": *
#set-options((loesungen: "nur"))
#aufgabe[A #loesung[ERSTE #metadata(0) <eins>]]
#aufgabe[B #loesung[LETZTE #metadata(0) <zwei>]]
#show-loesungen()
#context [Anzahl #query(<eins>).len() und #query(<zwei>).len()]
