// insert-a-word 0.5.0: alter und neuer Name zugleich.
// fehler: mm-luecken.insert-a-word: `line-spacing` (alt) und `leading` (neu) zugleich – nur `leading` schreiben
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(line-spacing: 2em, leading: 1em)[Die #iaword[Lücke].]
