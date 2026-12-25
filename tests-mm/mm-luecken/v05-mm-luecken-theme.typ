// mm-luecken 0.5.0: Themes colorful, mono, gray, outline (auch mit accent).
// erwartet: Der Hund bellt
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#for (theme, accent) in (("colorful", auto), ("mono", auto), ("mono", green.darken(30%)), ("gray", auto), ("outline", auto), ("outline", blue)) [
  #insert-a-word(theme: theme, accent: accent, distractors: ([Maus],))[Der #iaword[Hund] bellt.]
  #insert-a-word(theme: theme, accent: accent, solutions: true, distractors: ([Maus],))[Der #iaword[Hund] bellt.]
  #reset-iaword()
]
