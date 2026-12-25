// Reine Lösungsfassung: Ein Kasten zwischen zwei Aufgaben steht hinter der
// Lösung der Aufgabe davor, wenn `layout-fixes: true` im Kopf steht.
// erwartet: LOESUNG-EINS MERKKASTEN LOESUNG-ZWEI
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], solutions: "only", layout-fixes: true, print: true, shortcodes: none)
#show: it => { it; context {
  let find(name) = query(metadata).filter(m => m.value == name).first().location().position()
  let list = ("LOESUNG-EINS", "MERKKASTEN", "LOESUNG-ZWEI").map(n => (n, find(n)))
  list.sorted(key: p => p.last().page * 1000 + p.last().y / 1pt).map(p => p.first()).join(" ")
} }
#aufgabe[Eins #loesung[A #metadata("LOESUNG-EINS")]]
#memo[Kasten #metadata("MERKKASTEN")]
#aufgabe[Zwei #loesung[B #metadata("LOESUNG-ZWEI")]]
