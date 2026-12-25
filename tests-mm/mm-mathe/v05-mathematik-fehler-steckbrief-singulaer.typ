// mm-mathe 0.5.0: widersprüchliche Bedingungen brechen ab, statt ein Fehler-Dictionary zu liefern.
// fehler: mm-mathe.steckbrief: die Bedingungen legen die Funktion nicht eindeutig fest
#import "@preview/mm-mathe:0.5.0": *

#steckbrief("f(0)=1", "f(0)=2").math
