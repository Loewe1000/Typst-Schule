// physik 0.5.0: leerer Text ist kein zweiter Weg für „keine Einheit".
// fehler: mm-physik.datensatz: `unit: ""` – für „keine Einheit" `none` schreiben oder weglassen
#import "@preview/mm-physik:0.5.0": datensatz

#datensatz((1, 2), name: "Anzahl", unit: "")
