// physik 0.5.0: Zahlenwerte nach CODATA 2022 (NIST), Schlüssel in Kebab-Case,
// Ausgabe mit Dezimalkomma.
// erwartet: 9,81
// erwartet: 1,2345
// nicht: \d\.\d
#import "@preview/mm-physik:0.5.0": constants, konstante
#let soll = (
  c: 299792458.0, h: 6.62607015e-34, "h-eV": 4.135667696e-15, e: 1.602176634e-19, "k-B": 1.380649e-23, "N-A": 6.02214076e23,
  G: 6.67430e-11, "epsilon-0": 8.8541878188e-12, "mu-0": 1.25663706127e-6, "m-e": 9.1093837139e-31, "m-p": 1.67262192595e-27,
  "m-n": 1.67492750056e-27, u: 1.66053906892e-27, R: 8.314462618, g: 9.81, "v-sound": 343.0,
)
#for (name, wert) in soll {
  assert(calc.abs(constants.at(name).value / wert - 1) < 1e-9, message: name + ": " + repr(constants.at(name).value))
}
#assert.eq(constants.keys().filter(k => k not in soll), ())
#for k in constants.keys() { assert(not k.contains("_")) }
#for k in constants.values() [#k.name #k.symbol = #k.qty \ ]
#konstante("1.2345").qty
