// mm-energie 0.5.0: `max` ist größer als 0.
// fehler: mm-energie.energy-sketch: `max: 0` ist nicht größer als 0
#import "@preview/mm-energie:0.5.0": energy-sketch

#energy-sketch(("A", "B"), values: (3, 5), max: 0)
