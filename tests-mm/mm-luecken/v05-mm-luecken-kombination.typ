// mm-luecken 0.5.0: alle neuen Optionen zusammen, mit Lösungsoption aus mm-aufgaben.
// erwartet: Dichte
// erwartet: Masse
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword
#import "@preview/mm-aufgaben:0.5.0": set-options

#let text = [Die #iaword(hint: "first")[Dichte] ist der Quotient aus #iaword[Masse] und #iaword(hint: "length")[Volumen].]
#insert-a-word(
  blank-style: "letters", theme: "gray", bank-position: "left", numbered: true,
  uniform-blanks: true, distractors: ([Kraft], [Fläche]),
)[#text]
#set-options(solutions: "in-place")
#insert-a-word(
  blank-style: "box", theme: "outline", accent: blue, bank-position: "bottom", numbered: true,
  distractors: ([Kraft],),
)[#text]
#insert-a-word(solutions: false, blank-style: "dotted", theme: "mono", numbered: true)[#text]
#set-options(solutions: none)
#insert-a-word(solutions: true, blank-style: "letters", theme: "colorful", numbered: true)[#text]
