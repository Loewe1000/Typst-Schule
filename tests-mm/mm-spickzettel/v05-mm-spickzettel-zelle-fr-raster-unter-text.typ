// Ein eigenes Raster mit `1fr`-Zeilen unter (und über) Text bekommt in einer Zelle
// mit fester Höhe nur den Rest: Es darf nicht in die nächste Zelle ragen.
// erwartet: Einleitung
// erwartet: Schluss
#import "@preview/mm-spickzettel:0.5.0": *

#let raster(name) = grid(columns: 1fr, rows: (1fr, 1fr, auto), [oben], [Mitte], [unten #metadata(name) #label("ende-" + name)])
#let blatt(theme, spread) = {
  show: summify.with(title: [Raster], paper: "a5", theme: theme, spread: spread)
  topic(title: [Box])[
    #cell-rows(ratios: (1fr, 1fr, 1fr),
      cell(title: [Eins])[Einleitung

        #set par(leading: 0.75em)
        #raster("a")],
      cell(title: [Zwei #metadata("zwei") <zwei>])[Einleitung #raster("b") Schluss],
      cell(title: [Drei #metadata("drei") <drei>])[Text],
    )
  ]
}
#for theme in ("classic", "kacheln", "lehrbuch", "heft") { for spread in (false, true) { blatt(theme, spread) } }

#context for (ende, danach) in ((<ende-a>, <zwei>), (<ende-b>, <drei>)) {
  let (oben, unten) = (query(ende), query(danach))
  assert(oben.len() == 8 and unten.len() == 8)
  for (a, b) in oben.zip(unten) {
    assert(a.location().page() == b.location().page() and a.location().position().y < b.location().position().y,
      message: "Raster ragt in die nächste Zelle")
  }
}
