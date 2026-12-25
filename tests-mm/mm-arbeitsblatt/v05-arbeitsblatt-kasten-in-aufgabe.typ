// Ein Kasten in der Aufgabe oder in der Lösung löst keine Ausgabe aus: Jede
// Lösung steht genau einmal da.
// erwartet: EINS=1 ZWEI=1
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], solutions: "only", layout-fixes: true, print: true, shortcodes: none)
#show: it => { it; context {
  let count(name) = query(metadata).filter(m => m.value == name).len()
  [EINS=#count("e") ZWEI=#count("z")]
} }
#aufgabe[Eins #tip[Kasten in der Aufgabe] #loesung[A #metadata("e") #memo[Kasten in der Lösung]]]
#aufgabe[Zwei #loesung[B #metadata("z")]]
