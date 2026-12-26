// Material hinter und vor einer Aufgabe erscheint, je genau einmal
// erwartet: VORHER
// erwartet: NACHHER
// erwartet: Anzahl 1 und 1$
#import "@schule/aufgaben:0.3.0": *
#set-options((materialien: "folgend"))
#material(caption: [V])[VORHER #metadata(0) <vor>]
#aufgabe[A]
#material(caption: [N])[NACHHER #metadata(0) <nach>]
#context [Anzahl #query(<vor>).len() und #query(<nach>).len()]
