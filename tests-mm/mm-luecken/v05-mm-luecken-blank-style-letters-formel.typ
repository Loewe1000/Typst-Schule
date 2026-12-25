// mm-luecken 0.5.0: Formeln fallen bei `letters` auf die Linie zurück, auch mit Hinweis.
// erwartet: Es gilt
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(blank-style: "letters", uniform-blanks: true)[
  Es gilt #iaword(hint: "first")[$E = m c^2$] und #iaword(hint: "length")[$x$].
]
#insert-a-word(blank-style: "letters", solutions: true)[
  Es gilt #iaword[$E = m c^2$].
]
