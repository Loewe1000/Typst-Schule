// physik 0.5.0: ein alter Enum-Wert bricht mit „heißt jetzt" ab.
// fehler: mm-physik.polynom-regression: `notation: "sci"` ist kein gültiger Wert – erlaubt: `"decimal"`, `"scientific"`
#import "@preview/mm-physik:0.5.0": polynom-regression

#polynom-regression(x: (1, 2, 3), y: (2, 4, 6), degree: 1, notation: "sci").math
