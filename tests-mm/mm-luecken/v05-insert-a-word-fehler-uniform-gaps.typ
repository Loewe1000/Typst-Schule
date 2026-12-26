// insert-a-word 0.5.0: unbekannter Parameter, auch über `with`.
// fehler: mm-luecken.insert-a-word: unbekannter Parameter `uniform-gaps`
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#show: insert-a-word.with(uniform-gaps: true)
Die #iaword[Lücke].
