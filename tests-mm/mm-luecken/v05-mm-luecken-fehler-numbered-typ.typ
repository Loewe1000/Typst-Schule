// mm-luecken 0.5.0: `numbered` ist kein bool.
// fehler: mm-luecken.insert-a-word: `numbered` erwartet `true` oder `false`, bekam `"ja"` (str)
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(numbered: "ja")[Der #iaword[Hund] bellt.]
