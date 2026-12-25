// mm-luecken 0.5.0: `accent` wirkt nur bei mono und outline.
// fehler: mm-luecken.insert-a-word: `accent` wirkt nur bei `theme: "mono"` oder `theme: "outline"`, nicht bei `theme: "gray"`
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(theme: "gray", accent: red)[Der #iaword[Hund] bellt.]
