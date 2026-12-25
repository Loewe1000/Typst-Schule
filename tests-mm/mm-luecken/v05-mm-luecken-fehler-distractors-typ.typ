// mm-luecken 0.5.0: `distractors` ist kein Array.
// fehler: mm-luecken.insert-a-word: `distractors` erwartet eine Liste, bekam `"Maus"` (str)
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(distractors: "Maus")[Der #iaword[Hund] bellt.]
