// insert-a-word 0.5.0: der gewendete Schalter nennt den neuen Wert.
// fehler: mm-luecken.insert-a-word: `hide-words: true` heißt jetzt `word-bank: false`
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(hide-words: true)[Die #iaword[Lücke].]
