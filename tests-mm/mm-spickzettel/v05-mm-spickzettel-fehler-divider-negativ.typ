// Falscher Wert eines Thema-Schlüssels.
// fehler: mm-spickzettel.set-theme-overrides: `sizes.divider: -1pt` darf nicht negativ sein
#import "@preview/mm-spickzettel:0.5.0": *

#set-theme-overrides(sizes: (divider: -1pt))
