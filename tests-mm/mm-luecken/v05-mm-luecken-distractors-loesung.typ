// mm-luecken 0.5.0: In der Lösungsfassung sind Ablenkwörter durchgestrichen (strike);
// die benutzten Wörter stehen unverändert in den Lücken.
// erwartet: Maus
// erwartet: Hund
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword
#import "@preview/mm-aufgaben:0.5.0": set-options

#set-options(solutions: "in-place")
#insert-a-word(distractors: ([Maus],), uniform-blanks: true)[
  Der #iaword[Hund] bellt.
]
