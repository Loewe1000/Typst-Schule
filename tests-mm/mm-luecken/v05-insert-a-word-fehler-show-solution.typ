// insert-a-word 0.5.0: der eigene Lösungsschalter ist entfallen.
// fehler: mm-luecken.insert-a-word: `show-solution` gibt es nicht mehr – die Lücken folgen der Lösungsoption des Dokuments – weglassen und im Dokument `set-options(solutions: "in-place")` schreiben
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(show-solution: true)[Die #iaword[Lücke].]
