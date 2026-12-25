// daten.typ – interne Hilfen für Messreihen: Vorsatz-Faktoren (SI), damit
// Datensätze aus mm-physik (Schlüssel `prefix`) ohne Abhängigkeit umgerechnet werden.

/// SI-Vorsätze mit ihrem Faktor, von groß nach klein.
#let prefix-factors = (
  "Q": 1e30, // Quetta
  "R": 1e27, // Ronna
  "Y": 1e24, // Yotta
  "Z": 1e21, // Zetta
  "E": 1e18, // Exa
  "P": 1e15, // Peta
  "T": 1e12, // Tera
  "G": 1e9, // Giga
  "M": 1e6, // Mega
  "k": 1e3, // Kilo
  "": 1,
  "c": 1e-2, // Zenti
  "m": 1e-3, // Milli
  "u": 1e-6, // Mikro (μ)
  "n": 1e-9, // Nano
  "p": 1e-12, // Piko
  "f": 1e-15, // Femto
  "a": 1e-18, // Atto
  "z": 1e-21, // Zepto
  "y": 1e-24, // Yokto
  "r": 1e-27, // Ronto
  "q": 1e-30, // Quekto
)

/// Prüft, ob ein Vorsatz die Form `"e<n>"` hat (Zehnerpotenz, zum Beispiel `"e14"`).
///
/// - prefix (any): der zu prüfende Wert
/// -> bool
#let is-power-prefix(prefix) = type(prefix) == str and prefix.match(regex("^e-?\\d+$")) != none

/// Faktor eines Vorsatzes: `none` und `auto` liefern 1, `"k"` liefert 1000,
/// `"e14"` liefert 10^14.
///
/// - prefix (none, auto, str): Vorsatz wie in `datensatz(prefix: …)`
/// -> int, float
#let prefix-factor(prefix) = {
  if prefix == none or prefix == auto {
    1
  } else if is-power-prefix(prefix) {
    calc.pow(10, int(prefix.slice(1)))
  } else if prefix in prefix-factors {
    prefix-factors.at(prefix)
  } else {
    1
  }
}
