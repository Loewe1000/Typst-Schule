// Negative Luft um hohe Formeln.
// fehler: mm-spickzettel.summify: `theme-overrides.typography.math-air: 
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(theme-overrides: (typography: (math-air: -1pt)))
#topic[#cell[Text]]
