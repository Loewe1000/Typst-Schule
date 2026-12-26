// insert-a-word 0.5.0: Ein unbekannter Parameter ohne ähnlichen Namen nennt die gültigen.
// fehler: mm-luecken.insert-a-word: unbekannter Parameter `hide-words` – erlaubt: `word-bank`, `leading`
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(hide-words: true)[Die #iaword[Lücke].]
