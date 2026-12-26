// mm-mathe 0.5.0: ein falscher Text in `domain` einer Fläche nennt die erlaubten Werte.
// fehler: mm-mathe.graphen: `domain: "auto"` ist kein gültiger Wert – erlaubt: `auto`, `"intersections"`
#import "@preview/mm-mathe:0.5.0": *

#graphen($x^2 - 1$, areas: ((term: $x^2 - 1$, domain: "auto"),))
