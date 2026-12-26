// mm-spickzettel 0.5.0: die kleinen Helfer `hl`, `def`, `example` und `note`.
// erwartet: Stützvektor
// erwartet: Pfadregel: Produkt
// erwartet: Beispiel Zwei Würfel
// erwartet: Achtung
// erwartet: z. B. Pizza
#import "@preview/mm-spickzettel:0.5.0": *

#set page(width: 10cm, height: 6cm)
#topic(title: [Helfer])[
  #cell[
    Der Vektor heißt #hl(red)[Stützvektor]. #hl(blue, bold: false)[leicht]
    #def[Pfadregel][Produkt entlang des Pfades.]
    #def(color: green, sep: [ –])[Summenregel][Summe der Pfade.]
    #example(label: [Beispiel])[Zwei Würfel]
    #example[Pizza]
    #note(color: orange)[Achtung: Vorzeichen]
  ]
]
