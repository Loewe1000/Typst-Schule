// Exportiert werden nur `energy-sketch` und `internal`; `canvas`, `draw` und
// die alten Unterstrich-Namen sind weg.
// erwartet: energy-sketch, internal
#import "@preview/mm-energie:0.5.0" as es

#dictionary(es).keys().sorted().join(", ")
