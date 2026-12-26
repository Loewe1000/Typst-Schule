// mm-physik 0.5.0: berechnung rechnet durchgehend in SI. 46 Rechnungen, Sollwerte
// mit Python-Brüchen bestimmt; die Formeln enthalten keinen Umrechnungsfaktor.
#import "@preview/mm-physik:0.5.0": *
#let faelle = (
  ((s, t) => s / t, "km/h", 18.0, (5, "m"), (1, "s")),
  ((s, t) => s / t, "cm/s", 200.0, (4, "m"), (2, "s")),
  ((s, t) => s / t, "m/s", 16.666666666666668, (90, "km"), (1.5, "h")),
  ((s, t) => s / t, "km/h", 120.0, (90, "km"), (45, "min")),
  ((v, t) => v * t, "m", 200.0, (72, "km/h"), (10, "s")),
  ((v, t) => v / t, "m s⁻²", 5.0, (108, "km/h"), (6, "s")),
  ((v, t) => v / t, "m/s^2", 2.0, (50, "cm/s"), (250, "ms")),
  ((m, v) => m / v, "g/cm³", 2.7, (54, "g"), (20, "cm³")),
  ((m, v) => m / v, "kg/m³", 2700.0, (54, "g"), (20, "ml")),
  ((m, v) => m / v, "g/l", 0.5, (2.5, "mg"), (5, "cm^3")),
  ((r, v) => r * v, "t", 15.6, (7.8, "g/cm³"), (2, "m³")),
  (m => m * 9.81, "N", 2.4525, (250, "g")),
  ((f, a) => f / a, "Pa", 20000.0, (10, "N"), (5, "cm²")),
  ((f, a) => f / a, "bar", 15.0, (3, "kN"), (20, "cm^2")),
  (p => p, "hPa", 1013.25, (1, "atm")),
  (p => p, "atm", 1.9738465334320257, (2, "bar")),
  (p => p, "mmHg", 120.00985213530501, (16, "kPa")),
  (p => p, "kPa", 101.325, (760, "Torr")),
  ((p, t) => p * t, "kWh", 3.0, (1500, "W"), (2, "h")),
  ((p, t) => p * t, "kJ", 18.0, (60, "W"), (5, "min")),
  (e => e, "MJ", 9.0, (2.5, "kWh")),
  (e => e, "J", 4.806529902e-19, (3, "eV")),
  (e => e, "MeV", 2.808679083507343, (4.5e-13, "J")),
  (e => e, "kcal", 119.50286806883365, (500, "kJ")),
  ((q, u) => q * u, "Wh", 11.1, (3000, "mAh"), (3.7, "V")),
  ((i, t) => i * t, "Ah", 0.375, (250, "mA"), (90, "min")),
  ((u, i) => u / i, "kΩ", 2.25, (4.5, "V"), (2, "mA")),
  ((u, i) => u / i, "V/mA", 0.02, (2, "V"), (100, "mA")),
  ((q, m, d) => q / (m * d), "kJ/(kg·K)", 4.2, (42, "kJ"), (500, "g"), (20, "K")),
  ((q, m, d) => q / (m * d), "J/(g·°C)", 0.419, (4190, "J"), (1, "kg"), (10, "°C")),
  ((a, b) => a * b, "cm²", 12.0, (3, "cm"), (4, "cm")),
  ((a, b) => a * b, "ha", 20.0, (400, "m"), (0.5, "km")),
  (a => a * a * a, "l", 8.0, (2, "dm")),
  ((v, t) => v / t, "l/min", 25.0, (3, "m³"), (2, "h")),
  (n => 1 / n, "Hz", 50.0, (20, "ms")),
  (n => n, "1/min", 3000.0, (50, "Hz")),
  (n => n, "s⁻¹", 50.0, (3000, "U/min")),
  (t => t, "min", 1440.0, (1, "d")),
  (t => t, "d", 730.5, (2, "a")),
  ((f, s) => f * s, "N m", 3.0, (12, "N"), (25, "cm")),
  ((m, a) => m * a, "kN", 2.4, (1.2, "t"), (2, "m s^-2")),
  (p => p, "kW", 73.549875, (100, "PS")),
  (m => m, "kg", 1.992646882704e-26, (12, "u")),
  (a => a, "°", 85.94366926962348, (1.5, "rad")),
  (f => 1 / f, "nm", 500.0, (2, "1/µm")),
  ((d, x) => d * x, "N", 15.0, (5, "N/cm"), (30, "mm")),
)
#for (formel, ziel, soll, ..groessen) in faelle {
  let ist = berechnung(formel, datasets: groessen.map(((wert, einheit)) => datensatz((wert,), unit: einheit)), unit: ziel, prefix: none).values.first()
  assert(calc.abs(ist - soll) <= 1e-11 * calc.abs(soll), message: groessen.map(((w, e)) => str(w) + " " + e).join(", ") + " → " + ziel + ": " + repr(ist) + " statt " + repr(soll))
}

// Einheit als Inhalt zählt wie als Text
#let s = datensatz((5, 12), unit: [m])
#let t = datensatz((1, 2), unit: [s])
#for ziel in ([km/h], $"km"/"h"$, [km h#super[−1]], [km h⁻¹]) {
  assert.eq(berechnung((s, t) => s / t, datasets: (s, t), unit: ziel).values, (18.0, 21.6), message: repr(ziel))
}
// Ohne festen Faktor bleibt die Zahl stehen, ebenso bei Text, der keine Einheit ist
#for e in ("°C", "pH", "dB", "%", "Foo", "m/(s", "0,5 m") {
  assert.eq(internal.unit-factor(e), none, message: e)
  assert.eq(berechnung(x => x, datasets: (datensatz((7, 20), unit: e),), unit: e, prefix: none).values, (7, 20))
}
// In einer zusammengesetzten Einheit zählt ein unbekannter Teil als 1, die bekannten werden umgerechnet
#for (e, soll) in (("Foo/min", 1 / 60), ("km/Foo", 1000), ("dB/km", 1 / 1000), ("%/h", 1 / 3600), ("Foo/cm²", 10000), ("Foo/Bar", 1)) {
  assert(calc.abs(internal.unit-factor(e) - soll) < 1e-12 * soll, message: e)
  assert.eq(berechnung(x => x, datasets: (datensatz((7, 20), unit: e),), unit: e, prefix: none).values, (7, 20))
}
#let klicks = datensatz((120, 300), unit: "Klicks")
#for dauer in (datensatz((2, 5), unit: "min"), datensatz((120, 300), unit: "s")) {
  let rate(ziel) = berechnung((n, t) => n / t, datasets: (klicks, dauer), unit: ziel).values
  assert.eq(rate("Klicks/min"), (60.0, 60.0))
  assert.eq(rate("Klicks/s"), (1.0, 1.0))
}
#assert.eq(berechnung((r, t) => r * t, datasets: (datensatz((60,), unit: "Klicks/min"), datensatz((10,), unit: "s")), unit: "Klicks").values, (10.0,))
