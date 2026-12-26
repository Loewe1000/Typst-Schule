// Falscher Wert in `style.box` über `theme-overrides`.
// fehler: mm-spickzettel.summify: `theme-overrides.style.box: "
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(theme-overrides: (style: (box: "rund")))
