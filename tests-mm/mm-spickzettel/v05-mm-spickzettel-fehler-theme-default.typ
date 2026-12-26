// Fehlertest.
// fehler: mm-spickzettel.summify: `theme: "default"` ist kein gültiger Wert
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(theme: "default")
