// Falscher Typ eines Wertes in `theme-overrides`.
// fehler: mm-spickzettel.summify: `theme-overrides.typography.font-size` erwartet eine Länge
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(theme-overrides: (typography: (font-size: "big")))
