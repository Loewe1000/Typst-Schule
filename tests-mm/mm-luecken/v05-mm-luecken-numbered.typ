// mm-luecken 0.5.0: Nummerierung beginnt in jedem Lückentext bei 1.
// erwartet: Hund \(1\)
// erwartet: Katze \(2\)
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword
#import "@preview/mm-aufgaben:0.5.0": set-options

#insert-a-word(numbered: true)[Der #iaword[Hund] bellt, die #iaword[Katze] miaut.]
#set-options(solutions: "in-place")
#insert-a-word(numbered: true, uniform-blanks: true, word-bank: true)[Der #iaword[Hund] bellt, die #iaword[Katze] miaut.]
