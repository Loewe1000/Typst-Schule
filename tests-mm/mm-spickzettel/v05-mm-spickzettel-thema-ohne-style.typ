// Eigene Themen ohne `style`, mit teilweisem `style` und ohne die Schlüssel, die fehlen
// dürfen, ergänzen sich aus classic.
// erwartet: Ohne
// erwartet: Teil
// erwartet: Knapp
#import "@preview/mm-spickzettel:0.5.0": *

#let eigen = themes.classic
#{ let _ = eigen.remove("style") }
#set-theme(eigen)
#set page(width: 8cm, height: 4cm)
#topic(title: [Ohne], height: 2cm)[#cell(title: [Leiste])[x]]
#pagebreak()
#let teil = themes.kacheln
#(teil.style = (box: "note"))
#set-theme(teil)
#topic(title: [Teil], height: 2cm)[#cell(title: [Leiste])[x]]
#pagebreak()
#let knapp = themes.classic
#for key in ("palette", "grid", "shadow") { let _ = knapp.colors.remove(key) }
#for key in ("headline", "divider") { let _ = knapp.sizes.remove(key) }
#for key in ("title-font", "header-font", "tracking-limit") { let _ = knapp.typography.remove(key) }
#set-theme(knapp)
#topic(title: [Knapp], height: 2cm)[#cell(title: [Leiste])[x]]
