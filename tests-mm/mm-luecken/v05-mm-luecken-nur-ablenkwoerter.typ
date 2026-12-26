// mm-luecken 0.5.0: Ablenkwörter stehen auch ohne Lücke in der Wortbank;
// ohne Wörter und Ablenkwörter gibt es keine Wortbank.
// erwartet: Maus
// erwartet: Igel
// erwartet: Kein Wort
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(distractors: ([Maus], [Igel]))[Kein Wort.]
#insert-a-word[Gar nichts.]
#insert-a-word[]
