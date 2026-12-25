// mm-luecken 0.5.0: Ablenkwörter stehen zusätzlich in der Wortbank.
// erwartet: Maus
// erwartet: Igel
// erwartet: bellt
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(distractors: ([Maus], [Igel], "Hase"))[
  Der #iaword[Hund] bellt. Die #iaword[Katze] miaut.
]

#insert-a-word(distractors: ())[Der #iaword[Hund] bellt.]
