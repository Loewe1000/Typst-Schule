// Alter Schalter und neuer Parameter zugleich (neuer Wert weicht von der Vorgabe ab).
// fehler: mm-energie.energy-sketch: `hide-letters` (alt) und `labeled` (neu) zugleich – nur `labeled` schreiben
#import "@preview/mm-energie:0.5.0": energy-sketch

#energy-sketch(("A", "B"), hide-letters: true, labeled: false)
