// Falscher Wert in `style.header` über `theme-overrides`.
// fehler: mm-spickzettel.summify: `theme-overrides.style.header: "
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(theme-overrides: (style: (header: "leiste")))
