// insert-a-word 0.5.0: unbekannter Parameter mit Vorschlag.
// fehler: mm-luecken.insert-a-word: unbekannter Parameter `wordbank` – meintest du `word-bank`?
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(wordbank: false)[Die #iaword[Lücke].]
