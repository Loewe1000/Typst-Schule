// Beginnt die Seite mit kleiner Schrift, bleibt der Kopf mit `layout-fixes: true` an seiner Stelle.
// erwartet: gleich: true
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T #metadata("kopf")], print: true, layout-fixes: true, shortcodes: none)
Normale Seite
#pagebreak()
#[#set text(size: 7pt)
#set par(leading: 0.3em, spacing: 0.4em)
#block[Kleine Seite]]
#pagebreak()
#context {
  let y = query(metadata.where(value: "kopf")).map(m => m.location().position().y)
  [gleich: #(y.dedup().len() == 1 and y.len() >= 2)]
}
