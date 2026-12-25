// mm-luecken 0.5.0: iaword mit Hinweis: Anfangsbuchstabe und Buchstabenzahl.
// erwartet: Der
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#for form in ("line", "dotted", "box", "letters") [
  #insert-a-word(blank-style: form, word-bank: false)[
    Der #iaword(hint: "first")[Hund] bellt, die #iaword(hint: "length")[Katze] miaut, das #iaword(hint: none)[Pferd] wiehert.
  ]
  #reset-iaword()
]
#insert-a-word(solutions: true, word-bank: false)[Der #iaword(hint: "first")[Hund] bellt.]
