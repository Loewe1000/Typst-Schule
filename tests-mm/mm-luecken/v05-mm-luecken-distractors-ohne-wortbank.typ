// mm-luecken 0.5.0: `word-bank: false` hat Vorrang vor `distractors`.
// erwartet: Der Hund bellt
// nicht: Maus
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(word-bank: false, distractors: ([Maus],), solutions: true)[
  Der #iaword[Hund] bellt.
]
