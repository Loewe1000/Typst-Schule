// Negatives Maß in `ratios`.
// fehler: mm-spickzettel.cell-rows: `ratios[1]: -1fr` darf nicht negativ sein
#import "@preview/mm-spickzettel:0.5.0": *

#cell-rows(ratios: (auto, -1fr))[a][b]
