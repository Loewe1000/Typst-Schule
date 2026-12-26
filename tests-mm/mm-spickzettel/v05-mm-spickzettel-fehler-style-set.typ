// Falscher Wert in `style` über `set-theme-overrides`.
// fehler: mm-spickzettel.set-theme-overrides: `style.dividers: "dick"` ist kein gültiger Wert
#import "@preview/mm-spickzettel:0.5.0": *

#set-theme-overrides(style: (dividers: "dick"))
