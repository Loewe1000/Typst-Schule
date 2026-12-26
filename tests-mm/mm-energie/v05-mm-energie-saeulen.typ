// Gefüllte Säulen: Grenzwerte 0 und `max`, `none`, eine Farbe für alle,
// Farbe je Spalte, `line-width`, `label-gap`.
// erwartet: Ende der Seite
#import "@preview/mm-energie:0.5.0": energy-sketch

#energy-sketch(($E_"kin"$, $E_"pot"$, $E_"ges"$), values: (3, 7, none), max: 10, fills: (red, blue, green), label-size: 12pt, line-width: 80%, label-gap: 2pt, height: 4cm)

#energy-sketch(("A", "B", "C"), values: (0, 2.5, 5), max: 5, fills: blue)

#energy-sketch(("A", "B"), values: (1, 2), fills: (none, red), line-width: 100%)

Ende der Seite
