// mm-luecken 0.5.0: deutscher Wert für die Lückenform.
// fehler: mm-luecken.insert-a-word: `blank-style: "gepunktet"` heißt jetzt `"dotted"`
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(blank-style: "gepunktet")[Der #iaword[Hund] bellt.]
