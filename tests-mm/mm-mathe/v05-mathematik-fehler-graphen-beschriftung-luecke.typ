// mm-mathe 0.5.0: Beschriftung an einer Stelle außerhalb des Definitionsbereichs.
// fehler: mm-mathe.graphen: Beschriftung bei `x: −2` – dort ist die Funktion nicht definiert
#import "@preview/mm-mathe:0.5.0": *

#graphen((term: $sqrt(x)$, labels: ((x: -2, body: $f$),)))
