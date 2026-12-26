// mm-mathe 0.5.0: zu große Brüche brechen mit deutscher Meldung ab.
// fehler: mm-mathe.steckbrief: die Brüche werden für die exakte Rechnung zu groß – `notation: "decimal"` benutzen
#import "@preview/mm-mathe:0.5.0": *

#steckbrief("f(1.23456)=1", "f(2.34567)=0", "f(3.45678)=1", "f(4.56789)=0", "f(5.67891)=1", notation: "fraction").math
