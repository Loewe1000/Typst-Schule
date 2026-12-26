// mm-sitzplan: falscher Zonenwert in einem selbst gebauten Eintrag (Dictionary
// mit `students`) wird gemeldet statt in einer rohen Typst-Meldung zu enden.
// fehler: mm-sitzplan.sitzordnung: `depth: "vorne"` ist kein gültiger Wert – erlaubt: `none`, `"front"`
#import "@preview/mm-sitzplan:0.5.0": *
#let layout = "TT.TT\nTT.TT\n..P.."

#sitzordnung(layout, (students: ((name: "Anna", wishes: ("Ben",), position: (depth: "vorne")), (name: "Ben")), notes: ()))
