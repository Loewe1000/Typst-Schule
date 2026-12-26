// mm-spickzettel 0.5.0: ohne `mark-overflow` wird zu langer Inhalt unten still abgeschnitten (dokumentiert).
// erwartet: Anfang
// nicht: Inhalt zu lang
#import "@preview/mm-spickzettel:0.5.0": *

#set page(width: 6cm, height: 4cm)
#topic(title: [Abgeschnitten])[#cell[Anfang #lorem(200)]]
