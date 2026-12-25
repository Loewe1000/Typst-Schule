// insert-a-word 0.5.0: überzähliges Positionsargument.
// fehler: mm-luecken.insert-a-word: 1 Positionsargument, erlaubt ist keines
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word[Die #iaword[Lücke].][Zweiter Text]
