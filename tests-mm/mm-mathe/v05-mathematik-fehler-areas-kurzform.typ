// mm-mathe 0.5.0: nackte Terme in `areas` nennen die richtige Schreibweise.
// fehler: mm-mathe.graphen: `areas` erwartet Dictionaries, bekam nackte Terme – ausschreiben: `areas: ((term: $f$, domain: "intersections"),)`
#import "@preview/mm-mathe:0.5.0": *

#graphen($x^2$, $x + 2$, areas: ($x^2$, $x + 2$))
