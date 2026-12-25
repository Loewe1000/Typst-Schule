// mm-luecken 0.5.0: `letters` mit Lösung und gleich breiten Lücken; Wörter stehen
// Buchstabe für Buchstabe in den Kästchen, ein Leerzeichen bleibt eine Lücke.
// erwartet: H u n d
// erwartet: K a t z e
// nicht: Hund
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(blank-style: "letters", uniform-blanks: true, solutions: true, word-bank: false)[
  Der #iaword[Hund] bellt, die #iaword[Katze] miaut, das #iaword[blaue Feuer] brennt.
]
