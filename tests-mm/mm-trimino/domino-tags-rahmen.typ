// erwartet: Rahmen-ok
// Überschriften beginnen in jeder Drehung am linken Rand des Felds, also
// innerhalb einer Spalte der Kette alle an derselben Stelle.
// Früher ragten längere Überschriften bei hochkant liegenden Dominos über den Rahmen.
#import "@preview/mm-trimino:0.5.0": domino
#set page(paper: "a4", margin: 1.5cm)
#domino(pairs: (([$3^3$], [27]), ([$4^3$], [64]), ([$2^5$], [32]), ([$2^4$], [16]), ([$5^2$], [25])),
  tags: ([#metadata(none)<tag>Ergebnis der Rechnung], [#metadata(none)<tag>Potenz mit Exponent]), cards: false)
#context {
  let xs = query(<tag>).map(t => t.location().position().x / 1cm)
  assert(xs.len() >= 10)
  // Spalten sind mindestens 3 cm auseinander; darin darf nichts springen.
  let spalten = xs.map(x => calc.round(x, digits: 2)).dedup().sorted()
  for (a, b) in spalten.windows(2) { assert(b - a > 3, message: repr(spalten)) }
}
Rahmen-ok
