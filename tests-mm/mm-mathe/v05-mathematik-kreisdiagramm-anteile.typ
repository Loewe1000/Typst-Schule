// mm-mathe 0.5.0: percent: true schreibt die berechneten Anteile, false die Werte.
// erwartet: 30%
// erwartet: 50%
// erwartet: 20%
// erwartet: 33,3%
// erwartet: 66,7%
// erwartet: 3,5
// erwartet: 7,25
// nicht: \d\.\d
// nicht: \b0%
#import "@preview/mm-mathe:0.5.0": *

#kreisdiagramm((("A", 3), ("B", 5), ("C", 2)))
#kreisdiagramm((("A", 1), ("B", 2), ("C", 0)))
#kreisdiagramm((("A", 3.5), ("B", 7.25)), percent: false)
