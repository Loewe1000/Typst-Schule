// Ohne `layout-fixes` bleibt die Reihenfolge der Lösungsfassung wie bisher.
// erwartet: MERKKASTEN LOESUNG-EINS
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], solutions: "only", print: true, shortcodes: none)
#show: it => { it; context {
  let find(name) = query(metadata).filter(m => m.value == name).first().location().position()
  ("LOESUNG-EINS", "MERKKASTEN").map(n => (n, find(n))).sorted(key: p => p.last().page * 1000 + p.last().y / 1pt).map(p => p.first()).join(" ")
} }
#aufgabe[Eins #loesung[A #metadata("LOESUNG-EINS")]]
#memo[Kasten #metadata("MERKKASTEN")]
#aufgabe[Zwei #loesung[B]]
