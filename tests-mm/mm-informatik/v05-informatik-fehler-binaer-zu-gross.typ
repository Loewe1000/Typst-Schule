// bin-to-dec: mehr als 63 Ziffern endeten in einer rohen Meldung.
// fehler: mm-informatik.bin-to-dec: `"11111111111111111111111111111111111111…` ist zu groß
#import "@preview/mm-informatik:0.5.0": *
#bin-to-dec("1" * 64)
