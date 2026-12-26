// Das Symbol der Sozialform steht im Seitenrand und verschiebt die Überschrift nicht;
// in Spalten, Kästen und bei schmalem Rand steht es davor. Alle Symbole sind gleich breit.
// erwartet: PRÜFUNG ok
#import "@preview/mm-aufgaben:0.5.0": *
#set page(width: 15cm, height: 25cm, margin: 1.5cm)
#let marke(name) = [#metadata(none)#label(name)T]
#aufgabe(title: marke("ohne"))[A]
#aufgabe(title: marke("einzeln"), method: "individual")[A]
#aufgabe(title: marke("paar"), method: "pair")[A]
#aufgabe(title: marke("gruppe"), method: "group")[A]
#block(inset: 6pt, stroke: 1pt)[#aufgabe(title: marke("kasten"), method: "group")[A]]
#context {
  let x(name) = locate(label(name)).position().x
  for name in ("einzeln", "paar", "gruppe") { assert(calc.abs(x(name) - x("ohne")) < 0.1pt, message: name) }
  assert(x("kasten") > x("ohne") + 15pt, message: "kasten")
  let breite(method) = measure(internal.method-symbol(method)).width
  assert(breite("individual") == breite("pair") and breite("pair") == breite("group"))
  [PRÜFUNG ok]
}
