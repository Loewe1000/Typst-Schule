// physik 0.5.0: Einheiten und Vorsätze. Ein Vorsatz wird nur von einer bekannten
// Einheit getrennt; zusammengesetzte Einheiten bleiben ganz.
#import "@preview/mm-physik:0.5.0": *
#let faktor = internal.unit-scale
#let gleich(a, b, was) = assert(calc.abs(a - b) <= 1e-12 * calc.abs(b), message: was + ": " + repr(a) + " statt " + repr(b))

// Basiseinheiten und Einheiten, die wie Vorsatz und Einheit aussehen
#for e in ("min", "mol", "cd", "Pa", "rad", "Gy", "m²", "m^2", "cm²", "mm²", "cm³", "m/s", "km/h", "g/cm³", "N m", "N·m", "kg", "Torr", "ha", "PS", "pH", "T", "h", "°C", "atm", "m", "s", "V", "Schritte") {
  gleich(faktor(none, e), 1, e)
}
// Vorsatz vor bekannter Einheit
#for (e, f) in (mA: 1e-3, kV: 1e3, cm: 1e-2, dm: 1e-1, mm: 1e-3, km: 1e3, um: 1e-6, "µA": 1e-6, nF: 1e-9, hPa: 1e2, kPa: 1e3, MPa: 1e6, mbar: 1e-3, mmol: 1e-3, mmm: 1, kohm: 1e3, "kΩ": 1e3, ms: 1e-3, kWh: 1e3, MeV: 1e6, g: 1e-3, mg: 1e-6, mGy: 1e-3, mrad: 1) {
  gleich(faktor(none, e), f, e)
}
// Vorsatz als eigener Parameter
#gleich(faktor("k", "m"), 1e3, "k m")
#gleich(faktor("c", "m²"), 1e-4, "c m²")
#gleich(faktor("m", "m^3"), 1e-9, "m m^3")
#gleich(faktor("k", "W/m²"), 1e3, "k W/m²")
#gleich(faktor("e5", "Pa"), 1e5, "e5 Pa")
