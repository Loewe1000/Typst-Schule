// mm-luecken 0.5.0: `accent` ist keine Farbe.
// fehler: mm-luecken.insert-a-word: `accent` erwartet eine Farbe oder `auto`, bekam `"blau"` (str)
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(theme: "mono", accent: "blau")[Der #iaword[Hund] bellt.]
