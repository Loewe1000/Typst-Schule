// physik 0.5.0: der Sentinel `prefix: "1"` ist weg; das Aus ist `none`.
// fehler: mm-physik.datensatz: `prefix: "1"` ist kein gültiger Vorsatz – erlaubt: `none`, `auto`
#import "@preview/mm-physik:0.5.0": datensatz

#datensatz((1, 2, 3), prefix: "1")
