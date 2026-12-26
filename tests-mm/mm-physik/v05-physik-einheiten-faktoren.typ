// physik 0.5.0: Faktoren von Vorsatz und Einheit nach SI. Ein Vorsatz wird nur von
// einer bekannten Einheit getrennt.
#import "@preview/mm-physik:0.5.0": *
#let faktor = internal.unit-scale
#let gleich(a, b, was) = assert(calc.abs(a - b) <= 1e-12 * calc.abs(b), message: was + ": " + repr(a) + " statt " + repr(b))

// Basiseinheiten und Einheiten, die wie Vorsatz und Einheit aussehen
#for e in ("mol", "cd", "Pa", "rad", "Gy", "m²", "m^2", "m/s", "N m", "N·m", "kg", "pH", "T", "°C", "m", "s", "V", "Schritte", "Foo", "g/l") {
  gleich(faktor(none, e), 1, e)
}
// Vorsatz vor bekannter Einheit
#for (e, f) in (min: 60, h: 3600, ha: 1e4, atm: 101325, PS: 735.49875, Torr: 101325 / 760, "cm²": 1e-4, "mm²": 1e-6, "cm³": 1e-6, "km/h": 1 / 3.6, "g/cm³": 1000, "m/s²": 1, "kg m² s⁻³": 1, "(cm/s)²": 1e-4, "1/cm": 100, "W/(cm² K)": 1e4, "J/kg/K": 1, hl: 0.1, mA: 1e-3, kV: 1e3, cm: 1e-2, dm: 1e-1, mm: 1e-3, km: 1e3, um: 1e-6, "µA": 1e-6, nF: 1e-9, hPa: 1e2, kPa: 1e3, MPa: 1e6, mbar: 100, mmol: 1e-3, mmm: 1, kohm: 1e3, "kΩ": 1e3, ms: 1e-3, kWh: 3.6e6, MeV: 1.602176634e-13, g: 1e-3, mg: 1e-6, mGy: 1e-3, mrad: 1e-3) {
  gleich(faktor(none, e), f, e)
}
// Vorsatz als eigener Parameter
#gleich(faktor("k", "m"), 1e3, "k m")
#gleich(faktor("c", "m²"), 1e-4, "c m²")
#gleich(faktor("m", "m^3"), 1e-9, "m m^3")
#gleich(faktor("k", "W/m²"), 1e3, "k W/m²")
#gleich(faktor("e5", "Pa"), 1e5, "e5 Pa")
#gleich(faktor("m", "s⁻¹"), 1e3, "m s⁻¹")
#gleich(faktor("k", "Wh"), 3.6e6, "k Wh")
#gleich(faktor("k", "g"), 1, "k g")
