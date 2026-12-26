// Kaufmännisches Runden für alle gesetzten Zahlen.

/// Rundet kaufmännisch (die 5 weg von der Null). Gerechnet wird mit der
/// Dezimaldarstellung, damit 1,005 zu 1,01 wird, obwohl die Gleitkommazahl
/// knapp darunter liegt.
///
/// - value (int, float): Zahl
/// - digits (int): Nachkommastellen
/// -> int, float, decimal
#let round-half-up(value, digits) = {
  if type(value) == int { return value }
  // Außerhalb dieses Bereichs hat `decimal` nicht genug Stellen
  if calc.abs(value) >= 1e14 or digits > 12 { return calc.round(value, digits: digits) }
  let rounded = calc.round(decimal(str(calc.round(value, digits: 12))), digits: digits)
  if rounded == 0 { 0.0 } else { rounded }
}

/// Zerlegt eine Zahl in gerundete Mantisse und Zehnerexponent. Wird die
/// Mantisse beim Runden zu 10, steigt der Exponent: 9999,9 → 1,00 · 10⁴.
///
/// - value (int, float): Zahl
/// - digits (int): Nachkommastellen der Mantisse
/// -> dictionary
#let split-scientific(value, digits) = {
  if value == 0 { return (mantissa: 0, exponent: 0) }
  let exponent = int(calc.floor(calc.log(calc.abs(value), base: 10)))
  // Exakte Zehnerpotenzen liefern je nach Logarithmus 9,99… oder 0,99…
  let mantissa = calc.round(value / calc.pow(10.0, exponent), digits: 12)
  let rounded = round-half-up(mantissa, digits)
  if calc.abs(float(rounded)) >= 10 {
    exponent += 1
    mantissa = mantissa / 10
    rounded = round-half-up(mantissa, digits)
  }
  (mantissa: rounded, exponent: exponent)
}

/// Ist der Betrag gerundet genau 1? Nur dann entfällt der Faktor vor einer
/// Variablen.
///
/// - value (int, float): Zahl
/// - digits (int): Nachkommastellen
/// -> bool
#let rounds-to-one(value, digits) = float(round-half-up(calc.abs(value), digits)) == 1.0

/// Nachkommastellen, mit denen eine Zahl mindestens drei geltende Ziffern hat;
/// nie weniger als zwei: 2,18 → 2, 0,01975 → 4.
///
/// - value (int, float): Zahl
/// -> int
#let significant-places(value) = if value == 0 { 2 } else { calc.max(2, 2 - split-scientific(value, 2).exponent) }

/// Entfernt Rechenreste: 90,00000000000001 → 90. Gerundet wird auf
/// `significant` geltende Ziffern.
///
/// - value (int, float): Zahl
/// - significant (int): geltende Ziffern
/// -> int, float
#let clean-number(value, significant: 13) = {
  if type(value) != float or value == 0 or value.is-nan() or value.is-infinite() { return value }
  let exponent = int(calc.floor(calc.log(calc.abs(value))))
  if calc.abs(exponent) > 280 { return value }
  let cleaned = calc.round(value, digits: significant - 1 - exponent)
  if cleaned == 0 { value } else { cleaned }
}
