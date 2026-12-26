#import "@preview/zero:0.5.0": num as znum
#import "@preview/fancy-units:0.1.1": unit
#import "messwerttabellen.typ": praefix-faktor, ist-potenz-praefix, einheit-mit-praefix
#import "runden.typ": round-half-up, split-scientific, rounds-to-one

#let format-number(value, notation: "dec", digits: 2) = {
  if notation == "sci" {
    let (mantissa, exponent: exp) = split-scientific(value, digits)
    let mantissa_formatted = znum(str(mantissa), decimal-separator: ",", digits: digits)

    if exp == 0 {
      mantissa_formatted
    } else if exp == 1 {
      $#mantissa_formatted dot 10$
    } else {
      $#mantissa_formatted dot 10^#exp$
    }
  } else {
    // Prüfe ob Wert ganzzahlig ist
    if calc.round(value, digits: 10) == calc.round(value) {
      // Ganzzahlig -> keine Nachkommastellen
      str(int(calc.round(value)))
    } else {
      // Hat Nachkommastellen -> mit znum formatieren
      // `digits` schneidet ab, deshalb vorher runden
      znum(str(round-half-up(value, digits)), decimal-separator: ",", digits: digits)
    }
  }
}

#let format-unit(einheit) = {
  if einheit == none {
    none
  } else if type(einheit) == content {
    einheit
  } else {
    unit(per-mode: "fraction")[#einheit]
  }
}

#let combine-units(y_einheit, x_einheit, x_potenz: 1) = {
  let make-frac(y, x, pow) = {
    let y-part = if type(y) == content { y } else { $upright(#y)$ }
    let x-part = if type(x) == content { x } else { $upright(#x)$ }
    if pow == 1 { $frac(#y-part, #x-part)$ } else { $frac(#y-part, #x-part^#pow)$ }
  }

  if type(y_einheit) == str and type(x_einheit) == str and x_einheit.contains("/") {
    let parts = x_einheit.split("/")
    if parts.len() == 2 {
      let num = parts.at(0).trim()
      let den = parts.at(1).trim()
      if x_potenz == 1 {
        $frac(upright(#y_einheit) upright(#den), upright(#num))$
      } else {
        $frac(upright(#y_einheit) upright(#den)^#x_potenz, upright(#num)^#x_potenz)$
      }
    } else {
      make-frac(y_einheit, x_einheit, x_potenz)
    }
  } else {
    make-frac(y_einheit, x_einheit, x_potenz)
  }
}

#let format-equation-term(koeff, koeff-einheit, x-name, x-potenz, is-first, notation, precision, digits: 2) = {
  if calc.abs(koeff) < precision { return (skip: true) }

  // Prüfe ob Koeffizient nahe bei 1 oder -1 ist
  let abs-koeff = calc.abs(koeff)
  let koeff-ist-eins = rounds-to-one(abs-koeff, digits)

  let koeff-str = if koeff-ist-eins { "" } else { format-number(abs-koeff, notation: notation, digits: digits) }

  let term = if x-potenz == 0 {
    // Konstanter Term: immer Koeffizient anzeigen
    let koeff-str-const = format-number(abs-koeff, notation: notation, digits: digits)
    $#koeff-str-const #koeff-einheit$
  } else if x-potenz == 1 {
    // x^1 wird einfach als x geschrieben
    if koeff-ist-eins {
      $#koeff-einheit dot #x-name$
    } else {
      $#koeff-str #koeff-einheit dot #x-name$
    }
  } else {
    // x^2, x^3, etc.
    if koeff-ist-eins {
      $#koeff-einheit dot #x-name^#x-potenz$
    } else {
      $#koeff-str #koeff-einheit dot #x-name^#x-potenz$
    }
  }

  (skip: false, term: term, is-negative: koeff < 0)
}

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

#let format-simple-equation(y-name, koeffs, x-name, notation, precision, digits: 2) = {
  let strs = koeffs.map(k => format-number(calc.abs(k), notation: notation, digits: digits))

  // Erste Term: berücksichtige x^1 -> x
  let first-pow = koeffs.len() - 1
  let first-term = if first-pow == 0 {
    $#strs.at(0)$
  } else if first-pow == 1 {
    $#strs.at(0) #x-name$
  } else {
    $#strs.at(0) #x-name^#first-pow$
  }
  // Vorzeichen des ersten Koeffizienten mitschreiben
  let eq = if koeffs.at(0) < 0 { $y = -#first-term$ } else { $y = #first-term$ }

  for (i, k) in koeffs.slice(1).enumerate() {
    let pow = koeffs.len() - 2 - i
    if calc.abs(k) >= precision {
      // x^1 wird als x geschrieben, x^0 nur als Koeffizient
      let term = if pow == 0 {
        strs.at(i + 1)
      } else if pow == 1 {
        $#strs.at(i + 1) #x-name$
      } else {
        $#strs.at(i + 1) #x-name^#pow$
      }
      eq = if k >= 0 { $#eq + #term$ } else { $#eq - #term$ }
    }
  }
  eq
}

#let regression(x_param, y_param, algorithmus, format-function, koeffizienten-namen: (), min-punkte: 2, notation: "dec", precision: 1e-10) = {
  let extract-data(param) = {
    if type(param) == dictionary and "werte" in param {
      // Das Präfix gehört zur Einheit in der Gleichung (V/mA); die Zahlen bleiben wie im Datensatz
      let prefix = param.at("prefix", default: "1")
      let einheit = einheit-mit-praefix(prefix, param.einheit)
      let faktor = if ist-potenz-praefix(prefix) { praefix-faktor(prefix, param.einheit) } else { 1 }
      let skaliert(wert) = if type(wert) in (int, float) and faktor != 1 { wert * faktor } else { wert }
      (werte: param.werte.map(skaliert), einheit: einheit, name: param.name)
    } else {
      (werte: param, einheit: none, name: none)
    }
  }

  let x_data = extract-data(x_param)
  let y_data = extract-data(y_param)

  let gueltige_paare = ()
  for i in range(calc.min(x_data.werte.len(), y_data.werte.len())) {
    let x_val = x_data.werte.at(i)
    let y_val = y_data.werte.at(i)
    if x_val != none and y_val != none and type(x_val) != content and type(y_val) != content {
      gueltige_paare.push((x_val, y_val))
    }
  }

  assert(gueltige_paare.len() >= min-punkte, message: "Nicht genug gültige Datenpunkte")

  let koeffizienten = algorithmus(gueltige_paare)
  let math_output = format-function(koeffizienten, x_name: x_data.name, y_name: y_data.name, x_einheit: x_data.einheit, y_einheit: y_data.einheit, notation: notation, precision: precision)
  let math_digit_output(digits) = format-function(
    koeffizienten,
    x_name: x_data.name,
    y_name: y_data.name,
    x_einheit: x_data.einheit,
    y_einheit: y_data.einheit,
    notation: notation,
    precision: precision,
    digits: digits,
  )

  let result = (math: math_output, math-digits: math_digit_output)
  for (i, name) in koeffizienten-namen.enumerate() {
    result.insert(name, koeffizienten.at(i))
  }
  return result
}

/// Berechnet eine lineare Regression der Form $y = m x + b$.
///
/// Gibt ein Dictionary zurück mit:
/// - `math`: Formeldarstellung als `content`
/// - `math-digits`: Funktion `digits => content` für variable Nachkommastellen
/// - `m`: Steigung
/// - `b`: y-Achsenabschnitt
/// - `function`: Typst-Funktion `x => y`
///
/// - x_param (dictionary, array): x-Datensatz (von `datensatz()`) oder reines Werte-Array
/// - y_param (dictionary, array): y-Datensatz (von `datensatz()`) oder reines Werte-Array
/// - notation (string): Zahlennotation: `"dec"` (Dezimal) oder `"sci"` (Wissenschaftlich)
/// - precision (float): Schwellenwert, unterhalb dessen Terme als null behandelt werden
/// -> dictionary
#let lineare_regression(x_param, y_param, notation: "dec", precision: 1e-10) = {
  let algorithmus(paare) = {
    let n = paare.len()
    let (sx, sy) = (0, 0)
    for p in paare {
      sx += p.at(0)
      sy += p.at(1)
    }
    let (mx, my) = (sx / n, sy / n)
    let (num, den) = (0, 0)
    for p in paare {
      let dx = p.at(0) - mx
      let dy = p.at(1) - my
      num += dx * dy
      den += dx * dx
    }
    let m = num / den
    (m, my - m * mx)
  }

  let format-func(koeff, x_name: none, y_name: none, x_einheit: none, y_einheit: none, notation: "dec", precision: 1e-10, digits: 2) = {
    if x_einheit != none and x_einheit != "" and y_einheit != none and y_einheit != "" {
      let terms = (
        format-equation-term(koeff.at(0), combine-units(y_einheit, x_einheit), x_name, 1, true, notation, 1e-20, digits: digits),
        format-equation-term(koeff.at(1), format-unit(y_einheit), x_name, 0, false, notation, precision, digits: digits),
      )
      build-equation(y_name, terms.filter(t => not t.skip))
    } else {
      format-simple-equation(y_name, koeff, $x$, notation, precision, digits: digits)
    }
  }

  let result = regression(x_param, y_param, algorithmus, format-func, koeffizienten-namen: ("m", "b"), min-punkte: 2, notation: notation, precision: precision)
  result.insert("function", x => result.m * x + result.b)
  result
}

/// Berechnet eine quadratische Regression der Form $y = a x^2 + b x + c$.
///
/// Gibt ein Dictionary zurück mit `math`, `math-digits`, `function` sowie den Koeffizienten `a`, `b`, `c`.
///
/// - x_param (dictionary, array): x-Datensatz oder Werte-Array
/// - y_param (dictionary, array): y-Datensatz oder Werte-Array
/// - notation (string): Zahlennotation: `"dec"` oder `"sci"`
/// - precision (float): Schwellenwert für das Unterdrücken von Termen
/// -> dictionary
#let quadratische_regression(x_param, y_param, notation: "dec", precision: 1e-10) = {
  let algorithmus(paare) = {
    let n = paare.len()
    let (sx, sy, sx2, sx3, sx4, sxy, sx2y) = (0, 0, 0, 0, 0, 0, 0)
    for p in paare {
      let (x, y) = (p.at(0), p.at(1))
      let (x2, x3, x4) = (x * x, x * x * x, x * x * x * x)
      sx += x
      sy += y
      sx2 += x2
      sx3 += x3
      sx4 += x4
      sxy += x * y
      sx2y += x2 * y
    }

    let det_A = sx4 * (sx2 * n - sx * sx) - sx3 * (sx3 * n - sx * sx2) + sx2 * (sx3 * sx - sx2 * sx2)
    assert(det_A != 0, message: "Determinante ist null")

    let det_Ax = sx2y * (sx2 * n - sx * sx) - sx3 * (sxy * n - sx * sy) + sx2 * (sxy * sx - sx2 * sy)
    let det_Ay = sx4 * (sxy * n - sx * sy) - sx2y * (sx3 * n - sx * sx2) + sx2 * (sx3 * sy - sxy * sx2)
    let det_Az = sx4 * (sx2 * sy - sxy * sx) - sx3 * (sx3 * sy - sxy * sx2) + sx2y * (sx3 * sx - sx2 * sx2)

    (det_Ax / det_A, det_Ay / det_A, det_Az / det_A)
  }

  let format-func(koeff, x_name: none, y_name: none, x_einheit: none, y_einheit: none, notation: "dec", precision: 1e-10, digits: 2) = {
    if x_einheit != none and x_einheit != "" and y_einheit != none and y_einheit != "" {
      let terms = (
        format-equation-term(koeff.at(0), combine-units(y_einheit, x_einheit, x_potenz: 2), x_name, 2, true, notation, 1e-20, digits: digits),
        format-equation-term(koeff.at(1), combine-units(y_einheit, x_einheit), x_name, 1, false, notation, precision, digits: digits),
        format-equation-term(koeff.at(2), format-unit(y_einheit), x_name, 0, false, notation, precision, digits: digits),
      )
      build-equation(y_name, terms.filter(t => not t.skip))
    } else {
      format-simple-equation(y_name, koeff, $x$, notation, precision, digits: digits)
    }
  }

  let result = regression(x_param, y_param, algorithmus, format-func, koeffizienten-namen: ("a", "b", "c"), min-punkte: 3, notation: notation, precision: precision)
  result.insert("function", x => result.a * x * x + result.b * x + result.c)
  result
}

/// Berechnet eine Wurzel-Regression der Form $y = a sqrt(x) + b$.
///
/// Alle x-Werte müssen nicht-negativ sein.
/// Gibt ein Dictionary zurück mit `math`, `math-digits`, `function` sowie den Koeffizienten `a`, `b`.
///
/// - x_param (dictionary, array): x-Datensatz oder Werte-Array (alle Werte ≥ 0)
/// - y_param (dictionary, array): y-Datensatz oder Werte-Array
/// - notation (string): Zahlennotation: `"dec"` oder `"sci"`
/// - precision (float): Schwellenwert für das Unterdrücken von Termen
/// -> dictionary
#let wurzel_regression(x_param, y_param, notation: "dec", precision: 1e-10) = {
  let algorithmus(paare) = {
    for p in paare { assert(p.at(0) >= 0, message: "x-Werte müssen nicht-negativ sein") }
    let n = paare.len()
    let (sz, sy, sz2, szy) = (0, 0, 0, 0)
    for p in paare {
      let z = calc.sqrt(p.at(0))
      sz += z
      sy += p.at(1)
      sz2 += z * z
      szy += z * p.at(1)
    }
    let den = n * sz2 - sz * sz
    assert(den != 0, message: "Keine eindeutige Lösung")
    ((n * szy - sz * sy) / den, (sy * sz2 - sz * szy) / den)
  }

  let format-func(koeff, x_name: none, y_name: none, x_einheit: none, y_einheit: none, notation: "dec", precision: 1e-10, digits: 2) = {
    let (a, b) = (koeff.at(0), koeff.at(1))
    let a_str = format-number(a, notation: notation, digits: digits)
    let b_str = format-number(calc.abs(b), notation: notation, digits: digits)

    if x_einheit != none and x_einheit != "" and y_einheit != none and y_einheit != "" {
      let a_einheit = if type(y_einheit) == content and type(x_einheit) == content {
        $#y_einheit \/ sqrt(#x_einheit)$
      } else if type(y_einheit) == content {
        $#y_einheit \/ sqrt(upright(#x_einheit))$
      } else if type(x_einheit) == content {
        $upright(#y_einheit) \/ sqrt(#x_einheit)$
      } else {
        $upright(#y_einheit) / sqrt(upright(#x_einheit))$
      }

      let eq = $#y_name = #a_str #a_einheit dot sqrt(#x_name)$
      if calc.abs(b) >= precision {
        let b_einheit = format-unit(y_einheit)
        eq = if b >= 0 { $#eq + #b_str #b_einheit$ } else { $#eq - #b_str #b_einheit$ }
      }
      eq
    } else {
      let eq = $y = #a_str sqrt(x)$
      if calc.abs(b) >= precision {
        eq = if b >= 0 { $#eq + #b_str$ } else { $#eq - #b_str$ }
      }
      eq
    }
  }

  let result = regression(x_param, y_param, algorithmus, format-func, koeffizienten-namen: ("a", "b"), min-punkte: 2, notation: notation, precision: precision)
  result.insert("function", x => if x < 0 { none } else { result.a * calc.sqrt(x) + result.b })
  result
}

/// Berechnet eine exponentielle Regression der Form $y = b dot e^(a x)$.
///
/// Alle y-Werte müssen positiv sein.
/// Gibt ein Dictionary zurück mit `math`, `math-digits`, `function` sowie den Koeffizienten `a`, `b`.
///
/// - x_param (dictionary, array): x-Datensatz oder Werte-Array
/// - y_param (dictionary, array): y-Datensatz oder Werte-Array (alle Werte > 0)
/// - notation (string): Zahlennotation: `"dec"` oder `"sci"`
/// - precision (float): Schwellenwert für das Unterdrücken von Termen
/// -> dictionary
#let exponentielle_regression(x_param, y_param, notation: "dec", precision: 1e-10) = {
  let algorithmus(paare) = {
    for p in paare { assert(p.at(1) > 0, message: "y-Werte müssen positiv sein") }
    let n = paare.len()
    let (sx, sy_log, sx2, sxy_log) = (0, 0, 0, 0)
    for p in paare {
      let (x, y_log) = (p.at(0), calc.ln(p.at(1)))
      sx += x
      sy_log += y_log
      sx2 += x * x
      sxy_log += x * y_log
    }
    let den = n * sx2 - sx * sx
    assert(den != 0, message: "Keine eindeutige Lösung")
    let a = (n * sxy_log - sx * sy_log) / den
    let B = (sy_log * sx2 - sx * sxy_log) / den
    (a, calc.exp(B))
  }

  let format-func(koeff, x_name: none, y_name: none, x_einheit: none, y_einheit: none, notation: "dec", precision: 1e-10, digits: 2) = {
    let (a, b) = (koeff.at(0), koeff.at(1))

    // Prüfe ob a nahe bei 1 ist (dann wird nur "x" statt "1·x" angezeigt)
    let a_ist_eins = a > 0 and rounds-to-one(a, digits)
    let a_str = if a_ist_eins { "" } else { format-number(a, notation: notation, digits: digits) }

    // Prüfe ob b nahe bei 1 ist (dann wird "e^(...)" statt "1·e^(...)" angezeigt)
    let b_ist_eins = rounds-to-one(b, digits)
    let b_str = if b_ist_eins { "" } else { format-number(b, notation: notation, digits: digits) }

    if x_einheit != none and x_einheit != "" and y_einheit != none and y_einheit != "" {
      let a_einheit = if type(x_einheit) == content {
        $1 \/ #x_einheit$
      } else {
        unit(per-mode: "fraction")[1/#x_einheit]
      }
      let b_einheit = format-unit(y_einheit)

      // Baue Gleichung abhängig davon, ob a und b gleich 1 sind
      if b_ist_eins and a_ist_eins {
        $#y_name = #b_einheit dot e^(#a_einheit dot #x_name)$
      } else if b_ist_eins {
        $#y_name = #b_einheit dot e^(#a_str #a_einheit dot #x_name)$
      } else if a_ist_eins {
        $#y_name = #b_str #b_einheit dot e^(#a_einheit dot #x_name)$
      } else {
        $#y_name = #b_str #b_einheit dot e^(#a_str #a_einheit dot #x_name)$
      }
    } else {
      // Baue Gleichung abhängig davon, ob a und b gleich 1 sind
      if b_ist_eins and a_ist_eins {
        $y = e^x$
      } else if b_ist_eins {
        $y = e^(#a_str x)$
      } else if a_ist_eins {
        $y = #b_str dot e^x$
      } else {
        $y = #b_str dot e^(#a_str x)$
      }
    }
  }

  let result = regression(x_param, y_param, algorithmus, format-func, koeffizienten-namen: ("a", "b"), min-punkte: 2, notation: notation, precision: precision)
  result.insert("function", x => result.b * calc.exp(result.a * x))
  result
}

/// Berechnet eine Potenz-Regression der Form $y = a dot x^m$.
///
/// Alle x- und y-Werte müssen positiv sein.
/// Gibt ein Dictionary zurück mit `math`, `math-digits`, `function` sowie den Koeffizienten `a`, `m`.
///
/// - x_param (dictionary, array): x-Datensatz oder Werte-Array (alle Werte > 0)
/// - y_param (dictionary, array): y-Datensatz oder Werte-Array (alle Werte > 0)
/// - notation (string): Zahlennotation: `"dec"` oder `"sci"`
/// - precision (float): Schwellenwert für das Unterdrücken von Termen
/// -> dictionary
#let potenz_regression(x_param, y_param, notation: "dec", precision: 1e-10) = {
  let algorithmus(paare) = {
    for p in paare {
      assert(p.at(0) > 0, message: "x-Werte müssen positiv sein")
      assert(p.at(1) > 0, message: "y-Werte müssen positiv sein")
    }
    let n = paare.len()
    let (sx_log, sy_log, sx_log2, sxy_log) = (0, 0, 0, 0)
    for p in paare {
      let (x_log, y_log) = (calc.ln(p.at(0)), calc.ln(p.at(1)))
      sx_log += x_log
      sy_log += y_log
      sx_log2 += x_log * x_log
      sxy_log += x_log * y_log
    }
    let den = n * sx_log2 - sx_log * sx_log
    assert(den != 0, message: "Keine eindeutige Lösung")
    let m = (n * sxy_log - sx_log * sy_log) / den
    let B = (sy_log * sx_log2 - sx_log * sxy_log) / den
    (calc.exp(B), m)
  }

  let format-func(koeff, x_name: none, y_name: none, x_einheit: none, y_einheit: none, notation: "dec", precision: 1e-10, digits: 2) = {
    let (a, m) = (koeff.at(0), koeff.at(1))
    let a_ist_eins = rounds-to-one(a, digits)
    let m_str = format-number(m, notation: notation, digits: digits)

    if x_einheit != none and x_einheit != "" and y_einheit != none and y_einheit != "" {
      let a_einheit = if type(y_einheit) == content and type(x_einheit) == content {
        $frac(#y_einheit, #x_einheit^#m_str)$
      } else if type(y_einheit) == content {
        $frac(#y_einheit, upright(#x_einheit)^#m_str)$
      } else if type(x_einheit) == content {
        $frac(upright(#y_einheit), #x_einheit^#m_str)$
      } else {
        $frac(upright(#y_einheit), upright(#x_einheit)^#m_str)$
      }

      if a_ist_eins {
        $#y_name = #a_einheit dot #x_name^#m_str$
      } else {
        let a_str = format-number(a, notation: notation, digits: digits)
        $#y_name = #a_str #a_einheit dot #x_name^#m_str$
      }
    } else {
      if a_ist_eins {
        $y = x^#m_str$
      } else {
        let a_str = format-number(a, notation: notation, digits: digits)
        $y = #a_str dot x^#m_str$
      }
    }
  }

  let result = regression(x_param, y_param, algorithmus, format-func, koeffizienten-namen: ("a", "m"), min-punkte: 2, notation: notation, precision: precision)
  result.insert("function", x => if x <= 0 { none } else { result.a * calc.pow(x, result.m) })
  result
}

/// Berechnet eine Polynom-Regression beliebigen Grades.
///
/// Bestimmt die Koeffizienten $c_0, c_1, ..., c_n$ für $y = c_0 + c_1 x + ... + c_n x^n$.
/// Benötigt mindestens `grad + 1` gültige Datenpunkte.
/// Gibt ein Dictionary zurück mit `math`, `math-digits`, `function` sowie den Koeffizienten
/// `c0`, `c1`, ..., `c{grad}`.
///
/// - x_param (dictionary, array): x-Datensatz oder Werte-Array
/// - y_param (dictionary, array): y-Datensatz oder Werte-Array
/// - grad (int): Polynomgrad (z. B. `2` für quadratisch, `3` für kubisch)
/// - notation (string): Zahlennotation: `"dec"` oder `"sci"`
/// - precision (float): Schwellenwert für das Unterdrücken von Termen
/// -> dictionary
#let polynom_regression(x_param, y_param, grad, notation: "dec", precision: 1e-10) = {
  let algorithmus(paare) = {
    let n_koeff = grad + 1
    assert(paare.len() >= n_koeff, message: "Benötige mindestens " + str(n_koeff) + " Datenpunkte")

    let pow_safe(x, i) = if i == 0 { 1 } else { calc.pow(x, i) }

    let x_pow_sums = (2 * grad + 1) * (0,)
    let b_vec = n_koeff * (0,)

    for p in paare {
      let x = p.at(0)
      for i in range(x_pow_sums.len()) { x_pow_sums.at(i) += pow_safe(x, i) }
      for i in range(n_koeff) { b_vec.at(i) += p.at(1) * pow_safe(x, i) }
    }

    let matrix = ()
    for i in range(n_koeff) {
      let row = (n_koeff + 1) * (0,)
      for j in range(n_koeff) { row.at(j) = x_pow_sums.at(i + j) }
      row.at(-1) = b_vec.at(i)
      matrix.push(row)
    }

    for i in range(n_koeff) {
      let max_row = i
      for k in range(i + 1, n_koeff) {
        if calc.abs(matrix.at(k).at(i)) > calc.abs(matrix.at(max_row).at(i)) { max_row = k }
      }
      (matrix.at(i), matrix.at(max_row)) = (matrix.at(max_row), matrix.at(i))

      let pivot = matrix.at(i).at(i)
      assert(pivot != 0, message: "Matrix singulär")

      for j in range(i, n_koeff + 1) { matrix.at(i).at(j) /= pivot }
      for k in range(n_koeff) {
        if i != k {
          let factor = matrix.at(k).at(i)
          for j in range(i, n_koeff + 1) { matrix.at(k).at(j) -= factor * matrix.at(i).at(j) }
        }
      }
    }

    matrix.map(row => row.last())
  }

  let format-func(koeff, x_name: none, y_name: none, x_einheit: none, y_einheit: none, notation: "dec", precision: 1e-10, digits: 2) = {
    if x_einheit != none and x_einheit != "" and y_einheit != none and y_einheit != "" {
      let terms = ()
      for i in range(koeff.len() - 1, -1, step: -1) {
        let einheit = if i == 0 { format-unit(y_einheit) } else { combine-units(y_einheit, x_einheit, x_potenz: i) }
        terms.push(format-equation-term(koeff.at(i), einheit, x_name, i, terms.len() == 0, notation, precision, digits: digits))
      }
      build-equation(y_name, terms.filter(t => not t.skip))
    } else {
      let terms = ()
      for i in range(koeff.len() - 1, -1, step: -1) {
        if calc.abs(koeff.at(i)) >= precision {
          let abs_koeff = calc.abs(koeff.at(i))
          let koeff_ist_eins = rounds-to-one(abs_koeff, digits)

          let term = if i == 0 {
            // Konstanter Term: immer anzeigen
            let c_str = format-number(abs_koeff, notation: notation, digits: digits)
            $#c_str$
          } else if i == 1 {
            // x^1 Term
            if koeff_ist_eins {
              $x$
            } else {
              let c_str = format-number(abs_koeff, notation: notation, digits: digits)
              $#c_str x$
            }
          } else {
            // x^i Term (i >= 2)
            if koeff_ist_eins {
              $x^#i$
            } else {
              let c_str = format-number(abs_koeff, notation: notation, digits: digits)
              $#c_str x^#i$
            }
          }
          terms.push((term: term, is-negative: koeff.at(i) < 0, skip: false))
        }
      }
      if terms.len() == 0 { $y = 0$ } else { build-equation($y$, terms) }
    }
  }

  let koeff_namen = range(grad + 1).map(i => "c" + str(i))
  let result = regression(x_param, y_param, algorithmus, format-func, koeffizienten-namen: koeff_namen, min-punkte: grad + 1, notation: notation, precision: precision)
  result.insert("function", x => {
    let y = 0
    for i in range(grad + 1) {
      y += result.at("c" + str(i)) * if i == 0 { 1 } else { calc.pow(x, i) }
    }
    y
  })
  result
}
