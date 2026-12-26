// mm-mathe 0.5.0: nackte Messreihen in `datasets` nennen die richtige Schreibweise.
// fehler: mm-mathe.graphen: `datasets` erwartet Dictionaries, bekam nackte Messreihen – `datasets: ((x: …, y: …),)` schreiben
#import "@preview/mm-mathe:0.5.0": *

#graphen(datasets: ((0, 1, 2), (0, 1, 4)))
