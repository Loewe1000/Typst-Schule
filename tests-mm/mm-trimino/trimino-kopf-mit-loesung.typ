// trimino und domino: Steht vor dem Spiel schon Text auf der Seite, wandert
// der Kopf mit dem Lösungsbild auf die nächste Seite. Das Lösungswort bricht
// um, wenn es breiter ist als die Seite, und bleibt beim Lösungsbild.
// erwartet: kopf-seiten \(2, 4\)
// erwartet: wort-ok true
// erwartet: umbruch-ok true
#import "@preview/mm-trimino:0.5.0": domino, trimino
#set page(paper: "a4", margin: 1.5cm)
Vorher #v(14cm)
#trimino(title: [Titel#metadata(1)<kopf>], pairs: range(9).map(i => ([#i], [#(i + 10)])), cards: false, corners: "wheel", side: 7cm)
#pagebreak()
Vorher #v(14cm)
#domino(title: [Titel#metadata(1)<kopf>], pairs: range(9).map(i => ([#i], [#(i + 10)])), cards: false, side: 9cm)
#pagebreak()
#domino(title: [Wort#metadata(1)<wort>], layout: "stack", word: ("ABCDEFGHIJ" * 4) + "Z", solution: true, cards: false,
  pairs: range(40).map(i => ([#i], [#(i + 100)])))#metadata(1)<ende>
#pagebreak()
#context [
  kopf-seiten #repr(query(<kopf>).map(m => m.location().page()).dedup())

  wort-ok #(query(<wort>).last().location().page() == query(<ende>).first().location().page())

  // Alle Buchstabenkästchen liegen im Satzspiegel (rechter Rand 1,5 cm)
  umbruch-ok #(query(<ende>).first().location().position().x < page.width)
]
