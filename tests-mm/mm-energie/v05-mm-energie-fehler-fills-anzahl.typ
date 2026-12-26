// Weniger Farben als Spalten.
// fehler: mm-energie.energy-sketch: `fills` hat 1 Eintrag bei 2 Spalten – je Spalte eine Farbe angeben oder eine einzelne Farbe für alle
#import "@preview/mm-energie:0.5.0": energy-sketch

#energy-sketch(("A", "B"), values: (4, 3), fills: (red,))
