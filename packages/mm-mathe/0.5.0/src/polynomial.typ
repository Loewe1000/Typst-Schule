// Steckbriefaufgaben: Polynomfunktion aus Bedingungen.
#import "@preview/zero:0.5.0": num as zero-num
#import "rounding.typ": round-half-up, split-scientific, rounds-to-one
#import "internal/check.typ": fail, check-named, check-value, check-type, check-positional, show-value

// Formelzeichen der Koeffizienten, höchster Grad zuerst. `x` ist die Variable
// und fehlt deshalb.
#let coefficient-names = "abcdefghijklmnopqrstuvw".clusters()

// Rationale Arithmetik für exakte Bruchrechnung; ein Bruch ist (Zähler, Nenner).
#let rational-gcd(a, b) = {
  a = calc.abs(a)
  b = calc.abs(b)
  while b != 0 {
    let rest = calc.rem(a, b)
    a = b
    b = rest
  }
  a
}

// Produkt zweier ganzer Zahlen; Typst rechnet nur bis 2^63 genau.
#let product(a, b) = {
  if calc.abs(float(a) * float(b)) > 4e18 {
    fail("mm-mathe", "steckbrief", "die Brüche werden für die exakte Rechnung zu groß – `notation: \"decimal\"` benutzen oder einfachere Zahlen wählen")
  }
  a * b
}
#let rational(numerator, denominator) = {
  if numerator == 0 { return (0, 1) }
  let divisor = rational-gcd(numerator, denominator)
  let sign = if (numerator < 0) != (denominator < 0) { -1 } else { 1 }
  (sign * calc.quo(calc.abs(numerator), divisor), calc.quo(calc.abs(denominator), divisor))
}
#let rational-mul(a, b) = {
  // Vorher über Kreuz kürzen, damit die Zahlen klein bleiben
  let (p, q) = (rational(a.at(0), b.at(1)), rational(b.at(0), a.at(1)))
  rational(product(p.at(0), q.at(0)), product(p.at(1), q.at(1)))
}
#let rational-div(a, b) = rational-mul(a, if b.at(0) < 0 { (-b.at(1), -b.at(0)) } else { (b.at(1), b.at(0)) })
#let rational-sub(a, b) = {
  let divisor = rational-gcd(a.at(1), b.at(1))
  let (p, q) = (calc.quo(a.at(1), divisor), calc.quo(b.at(1), divisor))
  rational(product(a.at(0), q) - product(b.at(0), p), product(a.at(1), q))
}
#let rational-is-zero(a) = a.at(0) == 0
#let rational-is-negative(a) = a.at(0) < 0
#let rational-abs(a) = (calc.abs(a.at(0)), a.at(1))
#let rational-is-one(a) = a.at(0) == 1 and a.at(1) == 1
#let rational-is-larger(a, b) = calc.abs(a.at(0)) / a.at(1) > calc.abs(b.at(0)) / b.at(1)

// Text → Bruch, exakt: "3", "-1.5", ".5", "1/2", "2e-3".
#let text-to-rational(source) = {
  if source.contains("/") {
    let parts = source.split("/")
    return rational-div(text-to-rational(parts.at(0)), text-to-rational(parts.at(1)))
  }
  let parts = source.match(regex("^([+-]?)(\\d*)\\.?(\\d*)(?:[eE]([+-]?\\d+))?$")).captures
  let decimals = parts.at(2).trim("0", at: end)
  let digits = (parts.at(1) + decimals).trim("0", at: start)
  let shift = (if parts.at(3) == none { 0 } else { int(parts.at(3)) }) - decimals.len()
  if digits.len() + calc.abs(shift) > 18 {
    fail("mm-mathe", "steckbrief", "die Zahl `" + source + "` hat zu viele Stellen für die exakte Rechnung mit Brüchen – `notation: \"decimal\"` benutzen")
  }
  let numerator = if digits == "" { 0 } else { int(digits) }
  if parts.at(0) == "-" { numerator = -numerator }
  if shift >= 0 { rational(product(numerator, calc.pow(10, shift)), 1) } else { rational(numerator, calc.pow(10, -shift)) }
}

#let format-rational(value) = {
  let (numerator, denominator) = value
  if denominator == 1 { $#str(numerator)$ } else if numerator < 0 {
    $-frac(#str(-numerator), #str(denominator))$
  } else { $frac(#str(numerator), #str(denominator))$ }
}

// Nachkommastellen einer Zahl; `none` bei endlosen Dezimalzahlen (1/3).
#let decimal-places(value) = {
  let shown = str(calc.round(float(value), digits: 12))
  let places = if "." in shown { shown.split(".").last().len() } else { 0 }
  if places > 9 { none } else { places }
}

// Zahl im Format `"decimal"` oder `"scientific"`, kaufmännisch gerundet. Mit
// `exact: true` behält eine endliche Dezimalzahl alle ihre Stellen.
#let format-number(value, notation, digits: 2, exact: false) = {
  if notation == "scientific" {
    if exact and value != 0 {
      let mantissa = split-scientific(value, 12).mantissa
      let places = decimal-places(mantissa)
      if places != none { digits = calc.max(digits, places) }
    }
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
    str(int(calc.round(value)))
  } else {
    if exact {
      let places = decimal-places(value)
      if places != none { digits = calc.max(digits, places) }
    }
    zero-num(str(round-half-up(value, digits)), decimal-separator: ",", digits: digits)
  }
}

// Zerlegt eine Bedingung wie "f(2)=3" oder "f'(-1)=0" in Stelle, Wert (beide
// als Text mit Dezimalpunkt) und Ableitungsgrad.
#let parse-condition(condition) = {
  let example = "zum Beispiel `\"f'(2)=0\"`"
  if type(condition) != str {
    fail(
      "mm-mathe",
      "steckbrief",
      "Bedingung `" + show-value(condition) + "` (" + repr(type(condition)) + ") ist kein Text – " + example,
    )
  }
  let source = condition.replace(" ", "").replace("−", "-")
  let order = source.clusters().filter(cluster => cluster == "'").len()
  let x-match = source.match(regex("\(([^)]+)\)"))
  if x-match == none {
    fail("mm-mathe", "steckbrief", "Bedingung `" + show-value(condition) + "` nennt keine Stelle in Klammern – " + example)
  }
  let y-match = source.match(regex("=(.+)$"))
  if y-match == none {
    fail("mm-mathe", "steckbrief", "Bedingung `" + show-value(condition) + "` hat kein `=` – " + example)
  }
  // Dezimalkomma annehmen
  let x-text = x-match.captures.at(0).replace(",", ".")
  let y-text = y-match.captures.at(0).replace(",", ".")
  let number = regex("^[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?(/[+-]?(\d+\.?\d*|\.\d+))?$")
  for entry in (x-text, y-text) {
    if entry.match(number) == none {
      fail(
        "mm-mathe",
        "steckbrief",
        "Bedingung `" + show-value(condition) + "`: `" + entry + "` ist keine Zahl – Zahlen wie `2`, `-1,5` oder `1/2` schreiben",
      )
    }
  }
  for entry in (x-text, y-text) {
    if "/" in entry and float(entry.split("/").last()) == 0 {
      fail("mm-mathe", "steckbrief", "Bedingung `" + show-value(condition) + "`: `" + entry + "` teilt durch 0 – einen anderen Nenner schreiben")
    }
  }
  (x: x-text, y: y-text, order: order)
}

#let text-to-float(source) = {
  if source.contains("/") {
    let parts = source.split("/")
    float(parts.at(0)) / float(parts.at(1))
  } else {
    float(source)
  }
}

// Faktor und Exponent, die beim `order`-fachen Ableiten von x^exponent entstehen.
#let derive-power(exponent, order) = {
  let factor = 1
  for _ in range(order) {
    if exponent == 0 { return (0, 0) }
    factor = factor * exponent
    exponent = exponent - 1
  }
  (factor, exponent)
}

/// Bestimmt eine Polynomfunktion aus Bedingungen (Steckbriefaufgabe).
///
/// Die Positionsargumente sind die Bedingungen als Text: `"f(2)=3"`,
/// `"f'(-1)=0"`, `"f''(0)=6"`, `"f(1/2)=0,5"`. Die Zahl der Striche ist der
/// Grad der Ableitung, der Grad des Polynoms ist die Zahl der Bedingungen
/// minus 1. Legen die Bedingungen die Funktion nicht eindeutig fest, bricht
/// die Funktion mit einer Meldung ab.
///
/// Das Ergebnis ist ein Dictionary mit den Schlüsseln
/// - `ansatz`: allgemeine Funktionsgleichung $f(x) = a x^n + …$,
/// - `math`: Funktionsgleichung mit den berechneten Koeffizienten,
/// - `math-digits`: Funktion `digits => content`, wie `math` mit gewählter Stellenzahl,
/// - `function`: Funktion `x => f(x)` zum Rechnen und für `graphen`,
/// - `conditions`: die Bedingungen im Formelsatz (Array),
/// - `condition-system`: die Bedingungen untereinander,
/// - `equations`: die Gleichungen des Gleichungssystems (Array),
/// - `system`: das Gleichungssystem untereinander,
/// - `coefficients`: die Koeffizienten als Dictionary `(a: …, b: …, …)`, höchster Grad zuerst.
///
/// ```typ
/// #let sb = steckbrief("f(0)=1", "f'(0)=0", "f(1)=0")
/// #sb.math
/// ```
///
/// - notation (str): Zahlenformat der Koeffizienten: `"decimal"`, `"scientific"` oder `"fraction"` (exakte Brüche)
/// - tolerance (float, int): Betrag, unter dem eine Zahl als 0 gilt
/// - ..args (arguments): Positionsargumente sind die Bedingungen als Text; benannte Argumente nimmt der Sink nicht an, er fängt nur unbekannte Namen ab
/// -> dictionary
#let steckbrief(notation: "decimal", tolerance: 1e-10, ..args) = {
  check-named(
    "mm-mathe",
    "steckbrief",
    args,
    allowed: ("notation", "tolerance"),
  )
  check-value(
    "mm-mathe",
    "steckbrief",
    "notation",
    notation,
    ("decimal", "scientific", "fraction"),
  )
  check-type("mm-mathe", "steckbrief", "tolerance", tolerance, (float, int), example: "1e-10")
  let conditions = args.pos()
  check-positional(
    "mm-mathe",
    "steckbrief",
    conditions,
    min: 1,
    max: coefficient-names.len(),
    hint: "Bedingungen als Text angeben, zum Beispiel `steckbrief(\"f(0)=1\", \"f'(0)=0\")`",
  )

  let parsed = conditions.map(parse-condition)
  let degree = parsed.len() - 1
  let count = degree + 1 // Anzahl der Koeffizienten

  // Gleichungssystem: je Bedingung eine Zeile [x^0, x^1, …, x^n | y],
  // bei Ableitungen die abgeleiteten Potenzen.
  // Gerechnet wird mit t = x / scale: So bleiben die Potenzen in der Nähe von 1,
  // auch wenn die Stellen sehr groß oder sehr klein sind.
  let largest = calc.max(..parsed.map(condition => calc.abs(text-to-float(condition.x))))
  let scale = if largest == 0 { 1.0 } else { calc.pow(2.0, int(calc.round(calc.log(largest, base: 2)))) }
  let matrix = ()
  for condition in parsed {
    let x = text-to-float(condition.x) / scale
    let row = ()
    for i in range(count) {
      let (factor, exponent) = derive-power(i, condition.order)
      row.push(if factor == 0 { 0 } else if exponent == 0 { factor } else { factor * calc.pow(x, exponent) })
    }
    row.push(text-to-float(condition.y) * calc.pow(scale, condition.order))
    matrix.push(row)
  }

  // Gauß-Elimination mit Zeilentausch
  for i in range(count) {
    let pivot-row = i
    for k in range(i + 1, count) {
      if calc.abs(matrix.at(k).at(i)) > calc.abs(matrix.at(pivot-row).at(i)) {
        pivot-row = k
      }
    }
    if pivot-row != i {
      (matrix.at(i), matrix.at(pivot-row)) = (matrix.at(pivot-row), matrix.at(i))
    }
    let pivot = matrix.at(i).at(i)
    if calc.abs(pivot) <= tolerance {
      fail(
        "mm-mathe",
        "steckbrief",
        "die Bedingungen legen die Funktion nicht eindeutig fest (das Gleichungssystem hat keine eindeutige Lösung) – Bedingungen prüfen",
      )
    }
    for j in range(i, count + 1) {
      matrix.at(i).at(j) = matrix.at(i).at(j) / pivot
    }
    for k in range(count) {
      if k != i {
        let factor = matrix.at(k).at(i)
        for j in range(i, count + 1) {
          matrix.at(k).at(j) = matrix.at(k).at(j) - factor * matrix.at(i).at(j)
        }
      }
    }
  }
  let coefficients = matrix.enumerate().map(((i, row)) => row.last() / calc.pow(scale, i))

  // Dasselbe mit Brüchen für exakte Koeffizienten
  let exact-coefficients = if notation == "fraction" {
    let exact = ()
    for condition in parsed {
      let x = text-to-rational(condition.x)
      let row = ()
      for i in range(count) {
        let (factor, exponent) = derive-power(i, condition.order)
        row.push(if factor == 0 { (0, 1) } else if exponent == 0 { (factor, 1) } else {
          let power = (1, 1)
          for _ in range(exponent) { power = rational-mul(power, x) }
          rational-mul((factor, 1), power)
        })
      }
      row.push(text-to-rational(condition.y))
      exact.push(row)
    }
    for i in range(count) {
      let pivot-row = i
      for k in range(i + 1, count) {
        if rational-is-larger(exact.at(k).at(i), exact.at(pivot-row).at(i)) {
          pivot-row = k
        }
      }
      if pivot-row != i {
        (exact.at(i), exact.at(pivot-row)) = (exact.at(pivot-row), exact.at(i))
      }
      let pivot = exact.at(i).at(i)
      if rational-is-zero(pivot) {
        fail("mm-mathe", "steckbrief", "die Bedingungen legen die Funktion nicht eindeutig fest (das Gleichungssystem hat keine eindeutige Lösung) – Bedingungen prüfen")
      }
      for j in range(i, count + 1) {
        exact.at(i).at(j) = rational-div(exact.at(i).at(j), pivot)
      }
      for k in range(count) {
        if k != i {
          let factor = exact.at(k).at(i)
          if not rational-is-zero(factor) {
            for j in range(i, count + 1) {
              exact.at(k).at(j) = rational-sub(exact.at(k).at(j), rational-mul(factor, exact.at(i).at(j)))
            }
          }
        }
      }
    }
    exact.map(row => row.last())
  } else { () }

  // Gegebene Zahl aus einer Bedingung: alle Stellen, wie sie dastehen
  let given(source) = if notation == "fraction" {
    format-rational(text-to-rational(source))
  } else if notation == "decimal" and source.match(regex("[/eE]")) == none {
    let shown = source.trim("+", at: start).trim(".", at: end)
    if shown.starts-with(regex("-?\\.")) { shown = shown.replace(".", "0.") }
    zero-num(shown, decimal-separator: ",")
  } else {
    format-number(text-to-float(source), notation, exact: true)
  }

  // Gleichungen des Systems, einzeln und als Zeilen einer Matrix
  let equations = ()
  let system-rows = ()
  let widest-row = 0
  for condition in parsed {
    let x = text-to-float(condition.x)
    let terms = ()
    let cells = ()
    for i in range(degree, -1, step: -1) {
      let (factor, exponent) = derive-power(i, condition.order)
      if factor != 0 {
        let value = if exponent == 0 { factor } else { factor * calc.pow(x, exponent) }
        let name = math.italic(coefficient-names.at(degree - i))
        // Endliche Faktoren stehen genau da, sonst hätte das System andere Lösungen
        let term = if value == 0 { $0#name$ } else if notation == "fraction" {
          let size = rational-abs(rational-mul((factor, 1), range(exponent).fold((1, 1), (power, _) => rational-mul(power, text-to-rational(condition.x)))))
          if rational-is-one(size) { $#name$ } else { $#format-rational(size)#name$ }
        } else if calc.abs(value) == 1 {
          $#name$
        } else {
          let shown = format-number(calc.abs(value), notation, exact: true)
          $#shown#name$
        }
        if terms.len() == 0 {
          cells.push(if value < 0 { $-#term$ } else { term })
        } else {
          cells.push(if value < 0 { $-$ } else { $+$ })
          cells.push(term)
        }
        terms.push((term: term, negative: value < 0))
      }
    }

    let right-side = given(condition.y)
    widest-row = calc.max(widest-row, cells.len())
    system-rows.push((cells: cells, right-side: right-side))
    equations.push(if terms.len() == 0 {
      $0 = #right-side$
    } else {
      let equation = if terms.first().negative { $-#terms.first().term$ } else { terms.first().term }
      for entry in terms.slice(1) {
        equation = if entry.negative { $#equation - #entry.term$ } else { $#equation + #entry.term$ }
      }
      $#equation = #right-side$
    })
  }
  let system-layout = system-rows.map(row => {
    row.cells + ([],) * (widest-row - row.cells.len()) + ($=$, row.right-side)
  })

  // Die Bedingungen als eigenes System
  let condition-rows = parsed.map(condition => {
    let primes = if condition.order == 0 { [] } else { math.primes(condition.order) }
    (
      $f^#primes (#given(condition.x))$,
      $ = $,
      $#given(condition.y)$,
    )
  })

  let ansatz = {
    let equation = none
    for i in range(degree, -1, step: -1) {
      let name = math.italic(coefficient-names.at(degree - i))
      let term = if i == 0 { $#name$ } else if i == 1 { $#name\x$ } else { $#name\x^#i$ }
      equation = if equation == none { $f(x) = #term$ } else { $#equation + #term$ }
    }
    equation
  }

  // Funktionsgleichung aus Termen (term, negative)
  let join-equation(terms) = {
    if terms.len() == 0 { return $f(x) = 0$ }
    let equation = if terms.first().negative { $f(x) = -#terms.first().term$ } else { $f(x) = #terms.first().term$ }
    for entry in terms.slice(1) {
      equation = if entry.negative { $#equation - #entry.term$ } else { $#equation + #entry.term$ }
    }
    equation
  }

  let format-polynomial(digits: 2) = {
    let terms = ()
    for i in range(degree, -1, step: -1) {
      let value = coefficients.at(i)
      if calc.abs(value) >= tolerance {
        let size = calc.abs(value)
        let is-one = rounds-to-one(size, digits)
        let shown = format-number(size, notation, digits: digits)
        let term = if i == 0 {
          $#shown$
        } else if i == 1 {
          if is-one { $x$ } else { $#shown dot x$ }
        } else {
          if is-one { $x^#i$ } else { $#shown dot x^#i$ }
        }
        terms.push((term: term, negative: value < 0))
      }
    }
    join-equation(terms)
  }

  let format-exact-polynomial() = {
    let terms = ()
    for i in range(degree, -1, step: -1) {
      let value = exact-coefficients.at(i)
      if not rational-is-zero(value) {
        let size = rational-abs(value)
        let is-one = rational-is-one(size)
        let term = if i == 0 {
          format-rational(size)
        } else if i == 1 {
          if is-one { $x$ } else { $#format-rational(size) x$ }
        } else {
          if is-one { $x^#i$ } else { $#format-rational(size) x^#i$ }
        }
        terms.push((term: term, negative: rational-is-negative(value)))
      }
    }
    join-equation(terms)
  }

  let evaluate(x) = {
    let y = 0
    for i in range(count) {
      y = y + coefficients.at(i) * if i == 0 { 1 } else { calc.pow(x, i) }
    }
    y
  }

  let named-coefficients = (:)
  for i in range(count) {
    named-coefficients.insert(coefficient-names.at(i), coefficients.at(degree - i))
  }

  (
    ansatz: ansatz,
    math: if notation == "fraction" { format-exact-polynomial() } else { format-polynomial() },
    math-digits: digits => if notation == "fraction" { format-exact-polynomial() } else {
      format-polynomial(digits: digits)
    },
    function: evaluate,
    conditions: conditions.map(condition => {
      // Als Text gesetzt, damit das Komma keinen Abstand wie in einer Aufzählung bekommt
      let shown = condition.replace("−", "-").replace(regex("(\\d*)[.,](\\d+)"), found => {
        let (whole, decimals) = found.captures
        "\"" + (if whole == "" { "0" } else { whole }) + "," + decimals + "\""
      })
      eval("$" + shown + "$")
    }),
    condition-system: [$mat(delim: "|", column-gap: #0.2em, align: #right, ..#condition-rows)$],
    equations: equations,
    system: [$mat(delim: "|", column-gap: #0.2em, align: #right, ..#system-layout)$],
    coefficients: named-coefficients,
  )
}
