// mm-mathe 0.5.0: ein Bruch mit Nenner 0 wird erkannt.
// fehler: mm-mathe.steckbrief: Bedingung `"f(1/0)=2"`: `1/0` teilt durch 0
#import "@preview/mm-mathe:0.5.0": *

#steckbrief("f(1/0)=2").math
