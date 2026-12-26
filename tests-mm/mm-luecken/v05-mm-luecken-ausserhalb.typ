// mm-luecken 0.5.0: `iaword` vor und nach dem Lückentext kommt in keine Wortbank,
// Form, Nummern und Lösung des Blocks wirken nicht nach.
// erwartet: Katze
// erwartet: Davor steht
// erwartet: Danach schlicht
// nicht: Hund
// nicht: Maus
// nicht: (Katze.*){3}
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#set page(width: 14cm, height: auto)
Davor #iaword[Hund] steht.

#insert-a-word(blank-style: "box", theme: "gray", numbered: true, solutions: true, uniform-blanks: true)[
  Innen #iaword[Katze] ist.
]

Danach #iaword[Maus] schlicht.
