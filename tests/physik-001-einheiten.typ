// physik 0.0.1: berechnung mit Einheiten, Zahlen von Hand nachgerechnet.
#import "@schule/physik:0.0.1": *
#let rechne(f, einheit, ..saetze) = berechnung("y", einheit, saetze.pos().map(((w, e)) => datensatz("x", e, w)), f, auto-einheit: false).werte
#let pruefe(f, einheit, soll, ..saetze) = {
  let ist = rechne(f, einheit, ..saetze).map(w => calc.round(float(w), digits: 9))
  assert.eq(ist, soll.map(float), message: repr(einheit) + ": " + repr(ist) + " statt " + repr(soll))
}
#pruefe((s, t) => s / t, "m/s", (2, 4, 6, 8), ((2, 8, 18, 32), "m"), ((1, 2, 3, 4), "s"))
#pruefe((s, t) => s / t, "m/s", (2, 3), ((50, 150), "cm"), ((250, 500), "ms"))
#pruefe((s, t) => s / t, "cm/s", (200,), ((4,), "m"), ((2,), "s"))
#pruefe((s, t) => s / t, "km/h", (90, 120), ((90, 180), "km"), ((1, 1.5), "h"))
#pruefe((v, t) => v / t, "m/s²", (3,), ((6,), "m/s"), ((2,), "s"))
#pruefe((m, v) => m / v, "g/cm³", (2.7,), ((54,), "g"), ((20,), "cm³"))
#pruefe((m, v) => m / v, "g/cm^3", (2.7,), ((54,), "g"), ((20,), "cm^3"))
#pruefe((m, v) => m / v, "kg/m³", (2700,), ((54,), "g"), ((20,), "cm³"))
#pruefe((m, v) => m / v, "kg/l", (2,), ((500,), "g"), ((0.25,), "l"))
#pruefe(m => 10 * m, "N", (2, 5), ((200, 500), "g"))
#pruefe(m => 10 * m, "N", (20,), ((2,), "kg"))
#pruefe(m => m, "kg", (0.25,), ((250,), "g"))
#pruefe((a, b) => a * b, "cm²", (12,), ((3,), "cm"), ((4,), "cm"))
#pruefe((f, a) => f / a, "Pa", (20,), ((10,), "N"), ((0.5,), "m²"))
#pruefe((f, a) => f / a, "Pa", (20,), ((10,), "N"), ((5000,), "cm²"))
#pruefe((u, i) => u / i, "ohm", (20, 20), ((4, 8), "V"), ((200, 400), "mA"))
#pruefe(t => 60 * t, "s", (120,), ((2,), "min"))
#pruefe(n => n / 2, "mol", (1.5,), ((3,), "mol"))
#pruefe(e => e, "cd", (3,), ((3,), "cd"))
#pruefe(e => 2 * e, "Gy", (3,), ((1.5,), "Gy"))
#pruefe((q, m, t) => q / (m * t), "kJ/(kg·K)", (4.2,), ((42,), "kJ"), ((1,), "kg"), ((10,), "K"))

// Automatischer Vorsatz nur vor bekannten einfachen Einheiten
#let auto-satz(werte, einheit) = {
  let d = berechnung("y", einheit, datensatz("x", "", werte), x => x)
  (d.werte.map(w => calc.round(float(w), digits: 9)), d.einheit)
}
#assert.eq(auto-satz((1200, 2400), "Pa"), ((1.2, 2.4), "kPa"))
#assert.eq(auto-satz((0.002, 0.005), "A"), ((2.0, 5.0), "mA"))
#assert.eq(auto-satz((120, 240), "min"), ((120.0, 240.0), "min"))
#assert.eq(auto-satz((500,), "rad"), ((500.0,), "rad"))
#assert.eq(auto-satz((5,), "mol"), ((5.0,), "mol"))
#assert.eq(auto-satz((5,), "kg"), ((5.0,), "kg"))

// Leere Zellen bleiben leer
#assert.eq(berechnung("y", "V", (datensatz("x", "V", (1, none, 3)),), x => if x == none { none } else { 2 * x }, auto-einheit: false).werte, (2, none, 6))
#berechnung("y", "", messdaten("x", "s", 3), x => none).werte.len()
