// mm-luecken 0.5.0: Apostroph und gerade Anführungszeichen zählen als Zeichen,
// die Lücke behält ihre Kästchen.
// erwartet: D o n ’ t
// erwartet: " J a "
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#set page(width: 14cm, height: auto)
#insert-a-word(blank-style: "letters", solutions: true, word-bank: false)[
  Please #iaword[Don't] go, er sagt #iaword["Ja"].
]
