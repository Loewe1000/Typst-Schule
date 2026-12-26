// mm-luecken 0.5.0: deutscher Wert, die Meldung nennt die gültigen.
// fehler: mm-luecken.insert-a-word: `theme: "grau"` ist kein gültiger Wert – meintest du `"gray"`?
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(theme: "grau")[Der #iaword[Hund] bellt.]
