// physik 0.5.0: `auto-einheit: true` an datensatz ist jetzt `prefix: auto`.
// fehler: mm-physik.datensatz: `auto-einheit: true` heißt jetzt `prefix: auto`
#import "@preview/mm-physik:0.5.0": datensatz

#datensatz((1, 2), name: "Zeit", unit: "s", auto-einheit: true)
