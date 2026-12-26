// Negative Kontostände brechen ab, statt eine leere Spalte zu zeigen.
// fehler: mm-energie.energy-sketch: `values` enthält den negativen Wert `-3` – die Säulen beginnen bei 0; das Nullniveau so wählen, dass alle Werte mindestens 0 sind
#import "@preview/mm-energie:0.5.0": energy-sketch

#energy-sketch(("A", "B"), values: (4, -3))
