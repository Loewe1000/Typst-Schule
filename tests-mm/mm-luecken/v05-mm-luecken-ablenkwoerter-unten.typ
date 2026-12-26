// mm-luecken 0.5.0: `solutions: true` gilt auch für die Wortbank unten und links
// (Nummern hinter den Wörtern).
// erwartet: Hund \(1\)
// erwartet: Katze \(1\)
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(bank-position: "bottom", numbered: true, solutions: true, distractors: ([Maus],))[Der #iaword[Hund] bellt.]
#insert-a-word(bank-position: "left", numbered: true, solutions: true, distractors: ([Maus],))[Die #iaword[Katze] miaut.]
