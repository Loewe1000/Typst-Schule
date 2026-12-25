// mm-luecken 0.5.0: Wortbank oben, unten und links; `word-bank: false` hat Vorrang.
// erwartet: Der Hund bellt
// nicht: Zebra
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#for pos in ("top", "bottom", "left") [
  #insert-a-word(bank-position: pos, spacing: 0.6em)[Der #iaword[Hund] bellt, die #iaword[Katze] miaut.]
  #reset-iaword()
]
#insert-a-word(bank-position: "left", word-bank: false)[Der #iaword[Hund] bellt.]
#insert-a-word(bank-position: "bottom", word-bank: false, solutions: true, distractors: ([Zebra],))[Der #iaword[Hund] bellt.]
