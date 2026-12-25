// physik 0.5.0: die Abhilfe für `auto-einheit` hängt vom Wert ab (false war die Vorgabe von datensatz).
// fehler: mm-physik.datensatz: `auto-einheit: false` gibt es nicht mehr – Argument löschen, `prefix: none` ist die Vorgabe
#import "@preview/mm-physik:0.5.0": datensatz

#datensatz((1, 2), name: "Zeit", unit: "s", auto-einheit: false)
