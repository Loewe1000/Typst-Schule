// mm-mathe 0.5.0: eine falsche Lage einer Beschriftung nennt die erlaubten Werte.
// fehler: mm-mathe.graphen: `position: "tl"` ist kein gültiger Wert – erlaubt: `"top-left"`
#import "@preview/mm-mathe:0.5.0": *

#graphen((term: $x^2$, labels: ((x: 1, body: $f$, position: "tl"),)))
