// Falscher Wert in `style.dividers` über `theme-overrides`.
// fehler: mm-spickzettel.summify: `theme-overrides.style.dividers: "
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(theme-overrides: (style: (dividers: "dick")))
