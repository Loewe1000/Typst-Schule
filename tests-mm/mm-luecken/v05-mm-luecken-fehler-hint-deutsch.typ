// mm-luecken 0.5.0: deutscher Wert für den Hinweis, die Meldung nennt die gültigen.
// fehler: mm-luecken.iaword: `hint: "anfang"` ist kein gültiger Wert
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word[Der #iaword(hint: "anfang")[Hund] bellt.]
