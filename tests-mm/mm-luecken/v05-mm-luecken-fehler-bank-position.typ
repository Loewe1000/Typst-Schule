// mm-luecken 0.5.0: unbekannte Position der Wortbank.
// fehler: mm-luecken.insert-a-word: `bank-position: "right"` ist kein gültiger Wert
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(bank-position: "right")[Der #iaword[Hund] bellt.]
