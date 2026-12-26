// mm-luecken 0.5.0: deutscher Wert, die Meldung nennt die gültigen.
// fehler: mm-luecken.insert-a-word: `bank-position: "links"` ist kein gültiger Wert – erlaubt: `"top"`, `"bottom"`, `"left"`
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(bank-position: "links")[Der #iaword[Hund] bellt.]
