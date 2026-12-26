// mm-spickzettel 0.5.0: mehrere lose `cell` und `section` untereinander in einer
// Themenbox erscheinen alle (früher wurde nur die erste gezeigt, der Rest abgeschnitten).
// erwartet: Erste
// erwartet: Zweite
// erwartet: Dritte
// erwartet: Vierte
// erwartet: Überschrift A
// erwartet: Überschrift C
#import "@preview/mm-spickzettel:0.5.0": *

#set page(width: 8cm, height: 6cm)
#topic(title: [Box], height: 100%)[
  #cell[Erste]
  #cell[Zweite]
  #section[Überschrift A]
  #cell[Dritte]
  #cell(title: [Überschrift C])[Vierte]
]
