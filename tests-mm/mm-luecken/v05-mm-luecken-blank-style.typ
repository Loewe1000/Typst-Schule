// mm-luecken 0.5.0: Lückenformen line, dotted, box, letters.
// erwartet: Der
// erwartet: bellt
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#for form in ("line", "dotted", "box", "letters") [
  #insert-a-word(blank-style: form)[Der #iaword[Hund] bellt, die #iaword[Katze] miaut.]
  #reset-iaword()
]
