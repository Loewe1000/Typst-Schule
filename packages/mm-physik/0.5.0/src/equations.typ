// Interne Helfer für die Regressionen: Zahlen, Einheiten und Gleichungen
// setzen, Daten anpassen. Erreichbar über `mm-physik.internal`; keine
// zugesicherte Schnittstelle.
#import "@preview/zero:0.5.0": num as zero-num
#import "@preview/fancy-units:0.1.1": unit as fancy-unit
#import "units.typ": prefix-scale, is-compound, superscripts
#import "rounding.typ": round-half-up, split-scientific, rounds-to-one, significant-places
#import "internal/check.typ": fail, check-named, check-positional, check-type, check-value

/// Setzt eine Zahl dezimal oder in wissenschaftlicher Schreibweise.
///
/// - value (int, float): die Zahl
/// - notation (str): `"decimal"` oder `"scientific"`
/// - digits (auto, int): Nachkommastellen; `auto` = mindestens zwei und so viele, dass drei geltende Ziffern dastehen, sehr kleine und sehr große Zahlen in wissenschaftlicher Schreibweise
/// -> content, str
#let format-number(value, notation: "decimal", digits: auto) = {
  if digits == auto {
    let size = calc.abs(value)
    let is-whole = size < 1e15 and calc.round(size) >= 1 and calc.abs(size - calc.round(size)) < 1e-10
    if size != 0 and not is-whole and (size < 0.9995e-4 or size >= 1e7) { notation = "scientific" }
    digits = if notation == "scientific" { 2 } else { significant-places(value) }
  }
  if notation == "scientific" {
    let (mantissa, exponent) = split-scientific(value, digits)
    let shown = zero-num(str(mantissa), decimal-separator: ",", digits: digits)
    if exponent == 0 {
      shown
    } else if exponent == 1 {
      $#shown dot 10$
    } else {
      $#shown dot 10^#exponent$
    }
  } else if calc.abs(value) < 1e15 and calc.round(value, digits: 10) == calc.round(value) {
    // ganzzahlig: keine Nachkommastellen
    str(int(calc.round(value)))
  } else {
    // `digits` von zero schneidet ab, deshalb vorher runden
    zero-num(str(round-half-up(value, digits)), decimal-separator: ",", digits: digits)
  }
}

/// Steht der Betrag gesetzt als 1 da? Dann entfällt der Faktor.
///
/// - value (int, float): Zahl
/// - digits (auto, int): Nachkommastellen
/// -> bool
#let shows-one(value, digits) = rounds-to-one(value, if digits == auto { significant-places(value) } else { digits })

/// Setzt eine Einheit; Inhalt bleibt unverändert.
///
/// - unit (str, content, none): die Einheit
/// -> content, none
#let format-unit(unit) = {
  if unit == none {
    none
  } else if type(unit) == content {
    unit
  } else {
    fancy-unit(per-mode: "fraction")[#unit]
  }
}

/// Schreibweise einer Einheit in der Gleichung: `"cm^2"` → `"cm²"`,
/// `"uA"` → `"µA"`, `"ohm"` → `"Ω"`; Inhalt bleibt unverändert.
///
/// - unit (str, content, none): die Einheit
/// -> str, content, none
#let spell-unit(unit) = {
  if type(unit) != str { return unit }
  let raised(digits) = digits.replace("−", "-").clusters().map(c => superscripts.pairs().find(((_, plain)) => plain == c).at(0)).join()
  unit
    .replace(regex("\\^\\(?([-−]?\\d+)\\)?"), found => raised(found.captures.at(0)))
    .replace(regex("(^|[/·⋅*(\\s])u(\\p{L})"), found => found.captures.join("µ"))
    .replace("ohm", "Ω")
}

/// Klammert eine Einheit, die schon eine Hochzahl hat, bevor sie noch eine
/// bekommt: (cm²)².
///
/// - unit (str, content): die Einheit
/// -> str, content
#let group-unit(unit) = if not is-compound(unit) { unit } else if type(unit) == str { $(upright(#unit))$ } else { $(#unit)$ }

/// Bildet die Einheit eines Koeffizienten als Bruch aus y-Einheit und
/// x-Einheit (mit Potenz).
///
/// - y-unit (str, content): Einheit der y-Werte
/// - x-unit (str, content): Einheit der x-Werte
/// - x-power (int): Potenz der x-Einheit
/// -> content
#let combine-units(y-unit, x-unit, x-power: 1) = {
  let make-frac(y, x, power) = {
    let x = if power == 1 { x } else { group-unit(x) }
    let y-part = if type(y) == content { y } else { $upright(#y)$ }
    let x-part = if type(x) == content { x } else { $upright(#x)$ }
    if power == 1 { $frac(#y-part, #x-part)$ } else { $frac(#y-part, #x-part^#power)$ }
  }

  if type(y-unit) == str and type(x-unit) == str and x-unit.contains("/") {
    let parts = x-unit.split("/")
    if parts.len() == 2 {
      let numerator = parts.at(0).trim()
      let denominator = parts.at(1).trim()
      if x-power == 1 {
        $frac(upright(#y-unit) upright(#denominator), upright(#numerator))$
      } else {
        $frac(upright(#y-unit) upright(#denominator)^#x-power, upright(#numerator)^#x-power)$
      }
    } else {
      make-frac(y-unit, x-unit, x-power)
    }
  } else {
    make-frac(y-unit, x-unit, x-power)
  }
}

/// Setzt einen Summanden einer Gleichung mit Einheit. Liefert
/// `(skip: true)`, wenn der Koeffizient unter der Nullschwelle liegt, sonst
/// `(skip: false, term: …, is-negative: …)`.
///
/// - coefficient (int, float): Koeffizient
/// - unit (content, none): Einheit des Koeffizienten
/// - x-name (str, content, none): Bezeichnung der x-Größe
/// - x-power (int): Potenz der x-Größe; 0 = konstanter Summand
/// - notation (str): `"decimal"` oder `"scientific"`
/// - tolerance (float): Nullschwelle
/// - digits (auto, int): Nachkommastellen
/// -> dictionary
#let format-equation-term(
  coefficient,
  unit: none,
  x-name: none,
  x-power: 1,
  notation: "decimal",
  tolerance: 1e-10,
  digits: auto,
) = {
  if calc.abs(coefficient) <= tolerance { return (skip: true) }

  // Ein Koeffizient, der gerundet 1 oder -1 ist, wird nicht ausgeschrieben.
  let magnitude = calc.abs(coefficient)
  let is-one = shows-one(magnitude, digits)
  let shown = if is-one { "" } else { format-number(magnitude, notation: notation, digits: digits) }

  let term = if x-power == 0 {
    // konstanter Summand: Koeffizient immer zeigen
    let constant = format-number(magnitude, notation: notation, digits: digits)
    $#constant #unit$
  } else if x-power == 1 {
    if is-one {
      $#unit dot #x-name$
    } else {
      $#shown #unit dot #x-name$
    }
  } else {
    if is-one {
      $#unit dot #x-name^#x-power$
    } else {
      $#shown #unit dot #x-name^#x-power$
    }
  }

  (skip: false, term: term, is-negative: coefficient < 0)
}

/// Fügt Summanden aus `format-equation-term` zu einer Gleichung zusammen.
///
/// - y-name (str, content, none): linke Seite der Gleichung
/// - terms (array): Summanden, der höchste zuerst
/// -> content
#let build-equation(y-name, terms) = {
  if terms.len() == 0 { return $#y-name = 0$ }

  let equation = if terms.first().is-negative {
    $#y-name = -#terms.first().term$
  } else {
    $#y-name = #terms.first().term$
  }

  for term in terms.slice(1) {
    equation = if term.is-negative { $#equation - #term.term$ } else { $#equation + #term.term$ }
  }
  equation
}

/// Setzt ein Polynom ohne Einheiten in der Form $y = …$, Koeffizienten in
/// absteigender Ordnung.
///
/// - coefficients (array): Koeffizienten, der höchste zuerst
/// - x-name (content): Variable
/// - notation (str): `"decimal"` oder `"scientific"`
/// - tolerance (float): Nullschwelle; ein kleinerer Summand entfällt
/// - digits (auto, int): Nachkommastellen
/// -> content
#let format-simple-equation(
  coefficients,
  x-name: $x$,
  notation: "decimal",
  tolerance: 1e-10,
  digits: auto,
) = {
  let terms = ()
  for (i, k) in coefficients.enumerate() {
    if calc.abs(k) <= tolerance { continue }
    let power = coefficients.len() - 1 - i
    let shown = if power > 0 and shows-one(k, digits) { none } else {
      format-number(calc.abs(k), notation: notation, digits: digits)
    }
    let term = if power == 0 { $#shown$ } else if power == 1 { $#shown #x-name$ } else { $#shown #x-name^#power$ }
    terms.push((term: term, is-negative: k < 0))
  }
  build-equation($y$, terms)
}

/// Sind beide Einheiten angegeben? Nur dann trägt die Gleichung Einheiten.
///
/// - x-unit (str, content, none): Einheit der x-Werte
/// - y-unit (str, content, none): Einheit der y-Werte
/// -> bool
#let has-units(x-unit, y-unit) = x-unit != none and x-unit != "" and y-unit != none and y-unit != ""

/// Prüft die gemeinsamen Argumente der Regressionen und bricht bei alten
/// Namen, alten Werten und fehlenden Angaben ab.
///
/// - caller (str): Name der Regression
/// - x (any): der übergebene Wert von `x`
/// - y (any): der übergebene Wert von `y`
/// - notation (any): der übergebene Wert von `notation`
/// - tolerance (any): der übergebene Wert von `tolerance`
/// - unknown (arguments): der Sink der Regression
/// - example (str): Beispielaufruf für die Abhilfe
/// - allowed (array): alle benannten Parameter der Regression
/// -> none
#let check-fit-arguments(
  caller,
  x,
  y,
  notation,
  tolerance,
  unknown,
  example: "",
  allowed: ("x", "y", "notation", "tolerance"),
) = {
  check-positional("mm-physik", caller, unknown, hint: "die Messreihen benannt schreiben: `" + example + "`")
  check-named(
    "mm-physik",
    caller,
    unknown,
    allowed: allowed,
  )
  for (name, value) in (x: x, y: y) {
    if value == none {
      fail("mm-physik", caller, "`" + name + "` fehlt – `" + example + "` schreiben")
    }
    check-type("mm-physik", caller, name, value, (array, dictionary), example: "(1, 2, 3)")
    if type(value) == dictionary and "values" not in value {
      fail("mm-physik", caller, "`" + name + "` ist kein Datensatz – einen Datensatz aus `datensatz` oder eine Liste aus Zahlen übergeben")
    }
  }
  check-value(
    "mm-physik",
    caller,
    "notation",
    notation,
    ("decimal", "scientific"),
  )
  check-type("mm-physik", caller, "tolerance", tolerance, (float, int), example: "1e-10")
}

/// Passt eine Funktion an Messwerte an und setzt ihre Gleichung.
///
/// Liefert `(math: …, math-digits: …, coefficients: (…))`.
///
/// - x (dictionary, array): x-Datensatz oder Liste aus Zahlen
/// - y (dictionary, array): y-Datensatz oder Liste aus Zahlen
/// - solve (function): bekommt die gültigen Wertepaare, liefert die Koeffizienten als Liste
/// - format (function): setzt die Gleichung aus den Koeffizienten; benannte Argumente `x-name`, `y-name`, `x-unit`, `y-unit`, `notation`, `tolerance`, `digits`
/// - coefficient-names (array): Schlüssel der Koeffizienten im Ergebnis
/// - min-count (int): Mindestzahl gültiger Wertepaare
/// - powers (none, array): Potenz von x je Koeffizient; ein Summand, der höchstens den Anteil `tolerance` am größten y-Wert hat, entfällt in der Gleichung
/// - notation (str): `"decimal"` oder `"scientific"`
/// - tolerance (float): Nullschwelle, Anteil am größten y-Wert
/// - caller (str): Name der Regression für Fehlermeldungen
/// -> dictionary
#let fit(
  x,
  y,
  solve,
  format,
  coefficient-names: (),
  powers: none,
  min-count: 2,
  notation: "decimal",
  tolerance: 1e-10,
  caller: "fit",
) = {
  let extract(data) = {
    if type(data) == dictionary and "values" in data {
      // Werte mit Vorsatz in die Einheit umrechnen, die in der Gleichung steht
      let unit = spell-unit(data.at("unit", default: none))
      let factor = prefix-scale(data.at("prefix", default: none), unit)
      let scale(value) = if type(value) in (int, float) and factor != 1 { value * factor } else { value }
      (values: data.values.map(scale), unit: unit, name: data.at("name", default: none))
    } else {
      (values: data, unit: none, name: none)
    }
  }

  let x-data = extract(x)
  let y-data = extract(y)

  let pairs = ()
  for i in range(calc.min(x-data.values.len(), y-data.values.len())) {
    let x-value = x-data.values.at(i)
    let y-value = y-data.values.at(i)
    let is-number(value) = type(value) in (int, float, decimal)
    if is-number(x-value) and is-number(y-value) {
      pairs.push((x-value, y-value))
    }
  }

  if pairs.len() < min-count {
    fail(
      "mm-physik",
      caller,
      (if pairs.len() == 1 { "1 gültiges Wertepaar" } else { str(pairs.len()) + " gültige Wertepaare" })
        + ", nötig sind mindestens "
        + str(min-count)
        + " – mehr Messwerte angeben; leere Zellen zählen nicht",
    )
  }

  let coefficients = solve(pairs)
  // Nullschwelle bezogen auf die Messwerte: Bei Energien um 1e-19 J oder
  // Frequenzen um 1e14 Hz sind auch winzige Koeffizienten echte Summanden.
  let shown = if powers == none { coefficients } else {
    let x-size = calc.max(..pairs.map(pair => calc.abs(float(pair.at(0)))))
    let y-size = calc.max(..pairs.map(pair => calc.abs(float(pair.at(1)))))
    coefficients.zip(powers).map(((k, power)) => {
      let share = calc.abs(k) * if power == 0 { 1 } else { calc.pow(x-size, power) }
      if share <= tolerance * y-size { 0 } else { k }
    })
  }
  let math-digits(digits) = format(
    shown,
    x-name: if x-data.name == none { $x$ } else { x-data.name },
    y-name: if y-data.name == none { $y$ } else { y-data.name },
    x-unit: x-data.unit,
    y-unit: y-data.unit,
    notation: notation,
    tolerance: 0,
    digits: digits,
  )

  let named = (:)
  for (i, name) in coefficient-names.enumerate() {
    named.insert(name, coefficients.at(i))
  }
  (math: math-digits(auto), math-digits: math-digits, coefficients: named)
}
