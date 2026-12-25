// mathematik 0.5.0: umformung teilt am Relationszeichen und setzt den Schritt dahinter.
// erwartet: keine Lösung
// erwartet: = 11
// erwartet: 24
#import "@schule/mathematik:0.5.0": *

#umformung(($3x + 2 = 11$, $-2$), ($3x = 9$, $:3$), $x = 3$)

#umformung(($x/2 - 1/3 <= 4x$, $dot 6$), ($3x - 2 <= 24x$, $-3x$), $x != 5$, [keine Lösung], accent: red, row-gutter: 1em)
