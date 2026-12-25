// mm-luecken 0.5.0: Ein Ablenkwort ist kein Inhalt.
// fehler: mm-luecken.insert-a-word: `distractors` erwartet eine Liste aus Inhalten, enthält aber `3` (int)
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(distractors: ([Maus], 3))[Der #iaword[Hund] bellt.]
