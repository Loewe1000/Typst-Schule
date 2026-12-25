// insert-a-word 0.5.0: `hide-words: false` war die Vorgabe.
// fehler: mm-luecken.insert-a-word: `hide-words: false` heißt jetzt `word-bank: true` – das ist die Vorgabe, weglassen genügt
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(hide-words: false)[Die #iaword[Lücke].]
