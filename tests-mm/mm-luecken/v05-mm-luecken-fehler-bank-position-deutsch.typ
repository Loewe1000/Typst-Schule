// mm-luecken 0.5.0: deutscher Wert für die Position.
// fehler: mm-luecken.insert-a-word: `bank-position: "links"` heißt jetzt `"left"`
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(bank-position: "links")[Der #iaword[Hund] bellt.]
