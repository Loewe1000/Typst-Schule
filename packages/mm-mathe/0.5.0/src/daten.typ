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
  "h": 1e2, // Hekto
  "": 1,
  "d": 1e-1, // Dezi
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
    calc.pow(10.0, int(prefix.slice(1)))
  } else if prefix in prefix-factors {
    prefix-factors.at(prefix)
  } else {
    1
  }
}

/// Einheit als Text: Text bleibt, einfacher Inhalt (`[m/s]`, `[N m]`,
/// `$m/s^2$`) wird zu Text, alles andere liefert `none`.
///
/// - unit (str, content, none): Einheit
/// -> str, none
#let unit-text(unit) = {
  let read(it) = {
    if type(it) == str { return it }
    if type(it) != content { return none }
    let all(parts) = if none in parts { none } else { parts.join("") }
    if it.func() == [ ].func() { " " } else if it.func() == math.equation { read(it.body) } else if it.func() == math.frac {
      all(("(", read(it.num), ")/(", read(it.denom), ")"))
    } else if it.func() == math.attach {
      if it.fields().keys().any(key => key not in ("base", "t")) { return none }
      all((read(it.base), "^(", read(it.at("t", default: "1")), ")"))
    } else if it.func() == super { all(("^(", read(it.body), ")")) } else if it.has("children") { all(it.children.map(read)) } else if it.has("text") {
      if type(it.text) == str { it.text } else { none }
    } else if it.has("child") { read(it.child) } else { none }
  }
  let source = read(unit)
  if source == none { none } else { source.trim() }
}

/// Faktor des Vorsatzes für die Werte einer Reihe. Bei einer Einheit mit
/// Hochzahl gilt der Vorsatz mit: `prefix: "c"` vor `"m²"` ist 10⁻⁴,
/// `prefix: "m"` vor `"s⁻¹"` ist 1000. Rechnet wie `mm-physik`.
///
/// - prefix (none, auto, str): Vorsatz
/// - unit (str, content, none): Einheit
/// -> int, float
#let prefix-scale(prefix, unit) = {
  let factor = prefix-factor(prefix)
  let source = unit-text(unit)
  if type(prefix) != str or is-power-prefix(prefix) or source == none { return factor }
  // „1/s“ und „(m/s)²“ passen nicht: Dort steht der Vorsatz vor dem Bruch
  let found = source.match(regex("^[\\p{L}°%‰€]+(\\^\\([-−]?\\d+\\)|\\^?[-−]?\\d+|⁻?[⁰¹²³⁴⁵⁶⁷⁸⁹]+)"))
  if found == none { return factor }
  let superscripts = ("⁰": "0", "¹": "1", "²": "2", "³": "3", "⁴": "4", "⁵": "5", "⁶": "6", "⁷": "7", "⁸": "8", "⁹": "9", "⁻": "-", "−": "-", "^": "", "(": "", ")": "")
  let power = int(found.captures.first().clusters().map(c => superscripts.at(c, default: c)).join())
  if power >= 0 { calc.pow(float(factor), power) } else { 1 / calc.pow(float(factor), -power) }
}
