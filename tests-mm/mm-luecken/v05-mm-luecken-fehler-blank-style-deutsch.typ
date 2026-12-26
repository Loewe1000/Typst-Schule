// mm-luecken 0.5.0: deutscher Wert, die Meldung nennt die gültigen.
// fehler: mm-luecken.insert-a-word: `blank-style: "gepunktet"` ist kein gültiger Wert
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(blank-style: "gepunktet")[Der #iaword[Hund] bellt.]
