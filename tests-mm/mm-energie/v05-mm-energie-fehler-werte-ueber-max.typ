// Werte über `max` brechen ab, statt gekappt zu werden.
// fehler: mm-energie.energy-sketch: `values` enthält `12`, die volle Säule ist aber `max: 10` – `max` mindestens so groß wie den größten Wert wählen
#import "@preview/mm-energie:0.5.0": energy-sketch

#energy-sketch(("A", "B"), values: (12, 3))
