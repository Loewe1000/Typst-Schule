// mm-spickzettel 0.5.0: Akzentfarbe je Box und Themenwechsel mitten im Dokument.
// erwartet: Rot
// erwartet: Grün
// erwartet: Klassisch
// erwartet: Petrol
// erwartet: Gelb
// erwartet: Band
// erwartet: Zettel
#import "@preview/mm-spickzettel:0.5.0": *

#set page(width: 12cm, height: 7cm)
#beside[
  #topic(title: [Rot], accent: red)[#cell(title: [Leiste])[Inhalt]]
][
  #topic(title: [Grün], accent: green.darken(20%), radius: 2pt)[#cell(title: [Leiste])[Inhalt]]
][
  #topic(title: [Klassisch])[#cell(title: [Leiste])[Inhalt]]
]
#pagebreak()
#set-theme("kacheln")
#beside[
  #topic(title: [Petrol])[#cell(title: [Leiste])[Inhalt]]
][
  #topic(title: [Gelb], accent: yellow)[#cell(title: [Leiste])[Inhalt]]
]
#pagebreak()
#set-theme("lehrbuch")
#topic(title: [Band], height: 2.5cm, accent: red)[#cell(title: [Leiste])[Inhalt]]
#set-theme("heft")
#topic(title: [Zettel], height: 2.5cm, accent: yellow)[#cell(title: [Leiste])[Inhalt]]
