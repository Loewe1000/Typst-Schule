// Zu lange Beschriftungen brechen im Feld um, statt über den Rand zu laufen, und die nächste rückt nach.
// erwartet: PRÜFUNG ok
#import "@preview/mm-raster:0.5.0": *
#set page(width: 12cm, height: auto, margin: 1cm)
#let ende = [#metadata(none)#label("ende")]
#let lang = [#lorem(24) #ende]
#let felder = (kariert, punktiert, liniert)
#for feld in felder { feld(items: (lang, [Nächste #metadata(none)#label("nach")])) }
#context {
  for (e, n) in query(<ende>).zip(query(<nach>)) {
    assert(e.location().position().x <= 11cm, message: "läuft aus dem Feld")
    assert(n.location().position().y > e.location().position().y + 5pt, message: "verdeckt")
  }
  assert(query(<ende>).len() == 3)
  [PRÜFUNG ok]
}
