// Interne Helfer für Vorsätze, Einheiten und den Satz der Messwerttabelle.
// Erreichbar über `mm-physik.internal`; keine zugesicherte Schnittstelle.
#import "@preview/fancy-units:0.1.1": unit as fancy-unit
#import "@preview/zero:0.5.0": num as zero-num
#import "internal/check.typ": fail, check-value, show-value
#import "rounding.typ": round-half-up, split-scientific, significant-places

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

// Einheiten, die einen Vorsatz tragen können, mit ihrem Faktor zur SI-Einheit.
#let prefixable-units = (
  "m": 1, "g": 1e-3, "s": 1, "A": 1, "K": 1, "mol": 1, "cd": 1, "Hz": 1, "N": 1, "Pa": 1, "J": 1, "W": 1, "C": 1,
  "V": 1, "F": 1, "ohm": 1, "Ohm": 1, "\u{3a9}": 1, "\u{2126}": 1, "S": 1, "Wb": 1, "T": 1, "H": 1, "lm": 1, "lx": 1,
  "Bq": 1, "Gy": 1, "Sv": 1, "VA": 1, "Nm": 1, "As": 1, "Vs": 1, "Ws": 1, "rad": 1,
  "eV": 1.602176634e-19, "Wh": 3600, "Ah": 3600, "cal": 4.184, "l": 1e-3, "L": 1e-3, "bar": 1e5,
)

// Weitere bekannte Einheiten. Sie sehen zum Teil aus wie Vorsatz und Einheit
// (min, ha, PS), sind aber keine. Das Jahr hat 365,25 Tage, `u` ist die atomare
// Masseneinheit (CODATA 2022).
#let plain-units = (
  "1": 1, "kg": 1, "min": 60, "h": 3600, "d": 86400, "a": 31557600, "sr": 1, "°": calc.pi / 180,
  "t": 1000, "kt": 1e6, "Mt": 1e9, "u": 1.66053906892e-27, "ha": 1e4, "PS": 735.49875,
  "atm": 101325, "Torr": 101325 / 760, "mmHg": 133.322387415, "Ncm": 1e-2,
  // Anzahlen
  "U": 1, "Umdrehungen": 1, "Impulse": 1, "Imp": 1, "Schritte": 1, "Schläge": 1, "€": 1,
)

// Einheiten ohne festen Faktor: verschobene, logarithmische und Anteile.
#let factorless-units = ("°C", "pH", "dB", "%", "‰")

/// Prüft, ob ein Vorsatz die Form `"e<n>"` hat (Zehnerpotenz, zum Beispiel `"e14"`).
///
/// - prefix (any): der zu prüfende Wert
/// -> bool
#let is-power-prefix(prefix) = type(prefix) == str and prefix.match(regex("^e-?\\d+$")) != none

/// Prüft den Wert von `prefix` und bricht bei einem ungültigen Vorsatz ab.
///
/// - function (str): Name der aufrufenden Funktion
/// - prefix (any): der übergebene Wert
/// - allowed (array): erlaubte Sonderwerte neben den Vorsätzen (`none`, `auto`)
/// -> none
#let check-prefix(function, prefix, allowed: (none, auto)) = {
  if is-power-prefix(prefix) { return }
  let letters = prefix-factors.keys().filter(key => key != "")
  if type(prefix) == str and prefix != "" and prefix not in letters {
    fail(
      "mm-physik",
      function,
      "`prefix: "
        + show-value(prefix)
        + "` ist kein gültiger Vorsatz – erlaubt: "
        + (allowed.map(repr) + letters.map(repr)).map(entry => "`" + entry + "`").join(", ")
        + ", `\"e<n>\"` (Zehnerpotenz, zum Beispiel `\"e14\"`); einen anderen Vorsatz direkt in `unit` schreiben",
    )
  }
  check-value("mm-physik", function, "prefix", prefix, allowed + letters)
}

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

/// Ist die Einheit zusammengesetzt (`"m/s"`, `"m²"`, `"N m"`)?
///
/// - unit (str, content, none): Einheit
/// -> bool
#let is-compound(unit) = {
  let source = unit-text(unit)
  source != none and source.match(regex("[/·⋅*^²³⁻¹\\s\\d]")) != none
}

/// Trennt einen Vorsatz vom Anfang einer Einheit: nur, wenn der Rest eine
/// bekannte Einheit ist und die ganze Einheit nicht selbst schon eine ist.
///
/// - unit (any): einfache Einheit; nur Text wird zerlegt
/// -> array
#let split-unit-prefix(unit) = {
  if type(unit) == str and unit not in prefixable-units and unit not in plain-units and unit not in factorless-units {
    // Mikrozeichen (U+00B5) und griechisches My (U+03BC) stehen für `u`
    let unit = unit.replace(regex("^[µμ]"), "u")
    for (key, factor) in prefix-factors {
      if key != "" and unit.starts-with(key) and unit.slice(key.len()) in prefixable-units {
        return (factor, unit.slice(key.len()))
      }
    }
  }
  (1, unit)
}

#let superscripts = ("⁰": "0", "¹": "1", "²": "2", "³": "3", "⁴": "4", "⁵": "5", "⁶": "6", "⁷": "7", "⁸": "8", "⁹": "9", "⁻": "-")
#let unit-token = {
  let exponent = "\\^\\([-−]?\\d+\\)|\\^?[-−]?\\d+|⁻?[⁰¹²³⁴⁵⁶⁷⁸⁹]+"
  regex("^(?:(1)(?:\\s*)(/)|(\\()|(\\))(" + exponent + ")?|(/)|([·⋅*×\\s]+)|([\\p{L}°%‰€]+)(" + exponent + ")?)")
}

/// Zerlegt eine Einheit in Teile mit Hochzahl: `"kg m/s²"` liefert
/// `(("kg", 1), ("m", 1), ("s", -2))`. Ein `/` gilt für die nächste Einheit oder
/// Klammer. Ist der Text keine Einheit, kommt `none` heraus.
///
/// - unit (str, content, none): Einheit
/// -> array, none
#let unit-parts(unit) = {
  let rest = unit-text(unit)
  if rest == none { return none }
  let power(source) = if source == none { 1 } else {
    int(source.clusters().map(c => superscripts.at(c, default: c)).join().replace("−", "-").replace(regex("[\\^()]"), ""))
  }
  let parts = ()
  // Offene Klammern als (Vorzeichen der Hochzahl davor, Nummer des ersten Teils)
  let groups = ()
  let sign = 1
  while rest != "" {
    let found = rest.match(unit-token)
    if found == none { return none }
    rest = rest.slice(found.end)
    let (one, one-slash, open, close, group-power, slash, _, name, own-power) = found.captures
    if one-slash != none or slash != none { sign = -1 } else if open != none {
      groups.push((sign, parts.len()))
      sign = 1
    } else if close != none {
      if groups.len() == 0 { return none }
      let (outer, first) = groups.pop()
      let factor = outer * power(group-power)
      parts = parts.enumerate().map(((i, (name, p))) => (name, if i >= first { p * factor } else { p }))
      sign = 1
    } else if name != none {
      parts.push((name, sign * power(own-power)))
      sign = 1
    }
  }
  if groups.len() > 0 or parts.len() == 0 { none } else { parts }
}

/// Faktor einer Einheit zur SI-Einheit, Hochzahlen und Nenner mitgerechnet:
/// `"mA"` → 0,001, `"km/h"` → 1000/3600, `"cm²"` → 10⁻⁴, `"kWh"` → 3 600 000.
/// Liefert `none` bei einfachen Einheiten ohne festen Faktor (`"°C"`, `"pH"`,
/// `"dB"`, `"%"`), bei unbekannten und bei Text, der keine Einheit ist. In einer
/// zusammengesetzten Einheit zählen solche Teile als 1, die übrigen werden
/// umgerechnet: `"Klicks/min"` → 1/60. `°C` steht dort für eine
/// Temperaturdifferenz, zählt also wie K.
///
/// - unit (str, content, none): Einheit
/// -> int, float, none
#let unit-factor(unit) = {
  let parts = unit-parts(unit)
  if parts == none { return none }
  let factor = 1
  for (name, power) in parts {
    let (prefix, base) = split-unit-prefix(name)
    let size = if base in prefixable-units { prefix * prefixable-units.at(base) } else if name in plain-units { plain-units.at(name) } else if parts.len() > 1 { 1 } else { return none }
    // Negative Hochzahlen als Division, damit 1/0,001 genau 1000 bleibt
    factor = if power >= 0 { factor * calc.pow(size, power) } else { factor / calc.pow(size, -power) }
  }
  factor
}

/// Faktor des Vorsatzes für die Werte einer Reihe. Bei einer Einheit mit
/// Hochzahl gilt der Vorsatz mit: `prefix: "c"` vor `"m²"` ist 10⁻⁴.
///
/// - prefix (none, auto, str): Vorsatz
/// - unit (str, content, none): Einheit
/// -> int, float
#let prefix-scale(prefix, unit) = {
  let factor = prefix-factor(prefix)
  if type(prefix) != str or is-power-prefix(prefix) { return factor }
  let parts = unit-parts(unit)
  if parts == none { return factor }
  let source = unit-text(unit)
  // „1/s“ und „(m/s)²“: Der Vorsatz steht vor dem Bruch, nicht an der Einheit
  if source.starts-with(regex("[1(]")) { return factor }
  let power = parts.first().at(1)
  if power >= 0 { calc.pow(float(factor), power) } else { 1 / calc.pow(float(factor), -power) }
}

/// Faktor von Vorsatz und Einheit zur SI-Einheit. Einheiten ohne festen Faktor
/// und unbekannte Einheiten zählen als 1.
///
/// - prefix (none, auto, str): Vorsatz
/// - unit (str, content, none): Einheit
/// -> int, float
#let unit-scale(prefix, unit) = {
  let factor = unit-factor(unit)
  prefix-scale(prefix, unit) * if factor == none { 1 } else { factor }
}

/// Wählt zu einem Wert den Vorsatz, mit dem er zwischen 1 und 1000 liegt.
/// Liefert `(Faktor, neue Einheit)`; die Werte sind durch den Faktor zu teilen.
/// Nur bekannte einfache Einheiten bekommen einen Vorsatz; `""` steht für
/// „ohne Einheit", der Vorsatz steht dann allein.
///
/// - value (int, float): Vergleichswert, üblicherweise der kleinste Betrag
/// - unit (str, content, none): Einheit, mit oder ohne Vorsatz
/// -> array
#let convert-unit(value, unit) = {
  if type(value) not in (float, int) or value == 0 { return (1, unit) }
  let is-mass = unit == "kg"
  let (current-factor, base-unit) = if is-mass { (1e3, "g") } else { split-unit-prefix(unit) }
  if base-unit != "" and (base-unit not in prefixable-units or base-unit == "rad") { return (1, unit) }

  let base-value = calc.abs(value) * current-factor
  // Große Massen bleiben in kg
  if base-unit == "g" and base-value >= 1e3 { return (1e3 / current-factor, "kg") }
  for (key, factor) in prefix-factors {
    // Hekto und Dezi wählt niemand von selbst, Zenti nur beim Meter
    if key in ("h", "d") or (key == "c" and base-unit not in ("m", "")) { continue }
    // Der Rundungsrest von 0.001 / 1e-3 darf nicht zum nächsten Vorsatz führen
    let scaled = calc.round(base-value / factor, digits: 9)
    if scaled >= 1 and scaled < 1000 { return (factor / current-factor, key + base-unit) }
  }
  // Sehr große oder sehr kleine Zahlen: Basiseinheit ohne Vorsatz.
  (1 / current-factor, base-unit)
}

/// Wendet den automatisch gewählten Vorsatz auf eine Wertereihe an.
/// Liefert `(Werte, Einheit)`; eine Einheit als Inhalt bleibt unverändert,
/// ohne Einheit (`none`) steht der gewählte Vorsatz allein.
///
/// - values (array): Werte; `none` und Inhalt bleiben stehen
/// - unit (str, content, none): Einheit
/// -> array
#let apply-auto-prefix(values, unit) = {
  // Ohne Einheit (`none`) wird wie bisher mit der leeren Einheit gerechnet:
  // der Vorsatz steht dann allein im Kopf.
  let given = unit
  if unit == none { unit = "" }
  if type(unit) != str {
    return (values, unit)
  }

  let smallest = none
  for value in values {
    if type(value) != content and value != none and calc.abs(value) != 0 {
      if smallest == none or calc.abs(value) < smallest {
        smallest = calc.abs(value)
      }
    }
  }

  if smallest != none {
    let (factor, new-unit) = convert-unit(smallest, unit)
    if new-unit != none and new-unit != "" and factor != 1 {
      let scaled = values.map(value => {
        if type(value) == content or value == none {
          return value
        }
        return value / factor
      })
      return (scaled, new-unit)
    }
  }

  (values, given)
}

/// Setzt die Einheit im Tabellenkopf. `prefix: "e14"` steht für den Faktor
/// 10^14; ein führendes `u` wird zu µ, `ohm` zu Ω.
///
/// - prefix (none, auto, str): Vorsatz des Datensatzes
/// - unit (str): Einheit als Text
/// -> content
#let header-unit(prefix, unit) = {
  let spell(text) = if type(text) == str {
    let micro = if text.len() > 1 and text.starts-with("u") { "µ" + text.slice(1) } else { text }
    micro.replace("ohm", "Ω")
  } else {
    text
  }
  if prefix == none or prefix == auto {
    fancy-unit(per-mode: "fraction")[#spell(unit)]
  } else if prefix.starts-with("e") {
    [$10^(#prefix.slice(1))$ #fancy-unit(per-mode: "fraction")[#spell(unit)]]
  } else {
    fancy-unit(per-mode: "fraction")[#spell(prefix + unit)]
  }
}

/// Einheitliche Stellenzahl einer Reihe. Berechnet: mindestens zwei Nachkommastellen und
/// so viele, dass jeder Wert drei geltende Ziffern hat. Eingegebene Zahlen
/// bekommen genau so viele Stellen wie der genaueste Wert der Reihe (54, 108,
/// 13,5 → 54,0, 108,0, 13,5). Unter 0,0001 wechselt die Reihe in die wissenschaftliche Schreibweise.
///
/// - values (array): Werte der Reihe; leere Zellen und Inhalt zählen nicht
/// - computed (bool): berechnete Reihe?
/// -> dictionary
#let row-format(values, computed: false) = {
  let sizes = values.filter(value => type(value) in (int, float, decimal)).map(value => calc.abs(float(value)))
  let largest = calc.max(0, ..sizes)
  // Rechenreste wie 5e-17 neben normalen Werten sind Nullen
  let sizes = sizes.filter(size => size > 1e-12 * largest)
  if sizes.len() == 0 { return (digits: 2, scientific: false) }
  // Nachkommastellen, wie die Zahl dasteht. Mehr als acht hat niemand
  // eingegeben: Das ist ein Rechenergebnis wie 2/3 und zählt als berechnet.
  let given-places(value) = {
    let shown = str(calc.round(value, digits: 12))
    let given = if "." in shown { shown.split(".").last().len() } else { 0 }
    if given > 8 { none } else { given }
  }
  if calc.min(..sizes) < 0.9995e-4 {
    if computed { return (digits: 2, scientific: true) }
    let places = sizes.map(size => given-places(float(split-scientific(size, 12).mantissa)))
    return (digits: calc.max(..places.map(given => if given == none { 2 } else { given })), scientific: true)
  }
  let places = sizes.map(size => {
    let given = given-places(size)
    if given == 0 { 0 } else if computed or given == none { significant-places(size) } else { given }
  })
  (digits: calc.max(if computed { 2 } else { 0 }, ..places), scientific: false)
}

/// Setzt eine Teiltabelle aus Datensätzen gleicher Länge.
///
/// - datasets (array): Datensätze
/// - row-height (auto, length): Zeilenhöhe
/// - header (none, array): Kopfzeile über den Wertespalten
/// - digits (auto, int): Nachkommastellen, wenn der Datensatz keine eigenen nennt; `auto` = passend zu den Werten
/// -> content
#let render-measurement-table(
  datasets,
  row-height: auto,
  header: none,
  digits: auto,
) = [
  // Eingebautes `grid` statt tablex: tablex braucht für seine Positionen
  // mehrere Layout-Durchläufe; in Material oder Lösungen einer Aufgabe
  // reichten Typsts fünf dann nicht („document did not converge"). `grid`
  // statt `table`, damit `set table`/`show table` eines Dokuments oder Themes
  // die Messwerttabelle wie bisher nicht berührt.
  #grid(
    stroke: 0.5pt,
    inset: 2.5mm,
    columns: (auto, ..(datasets.at(0).values.len()) * (1fr,)),
    rows: datasets.len() * (row-height,),
    align: (left + horizon, ..(datasets.at(0).values.len()) * (center + horizon,)),
    // Bezeichnungsspalte und Kopfzeile sind getönt.
    fill: (x, y) => if x == 0 or (header != none and y == 0) { rgb(255, 255, 255).darken(5%) },

    // Kopfzeile und Datenzeilen
    ..if header != none {
      while header.len() < datasets.at(0).values.len() {
        header.push([])
      }
      ([],) + header.map(c => strong(c))
    },

    ..for dataset in datasets {
      // Hat irgendein Wert echte Nachkommastellen?
      let has-decimals = false
      for value in dataset.values {
        if type(value) != content and value != none {
          let shown = str(value)
          if shown.contains(".") {
            let decimals = shown.split(".").at(1)
            if decimals.trim("0") != "" {
              has-decimals = true
              break
            }
          }
        }
      }

      // Stellenzahl des Datensatzes, sonst die der Tabelle
      let own-digits = dataset.at("digits", default: auto)
      let dataset-digits = if own-digits == auto or own-digits == none { digits } else { own-digits }
      let scientific = false
      if dataset-digits == auto { (digits: dataset-digits, scientific: scientific) = row-format(dataset.values, computed: dataset.at("computed", default: false)) }
      let name = dataset.at("name", default: none)
      let unit = dataset.at("unit", default: none)

      (
        (
          (if name == none { [] } else { name })
            + if unit != none and unit != "" {
              (
                " in "
                  + if type(unit) == content {
                    // Inhalt (zum Beispiel $Omega$) unverändert setzen
                    unit
                  } else {
                    header-unit(dataset.at("prefix", default: none), unit)
                  }
              )
            }
        ),
        ..dataset.values.map(x => {
          // Leere Zellen leer lassen, Inhalt unverändert setzen, Zahlen formatieren
          if x == none or x == "" { [] } else if type(x) == content { x } else {
            if scientific and float(x) != 0 {
              let (mantissa, exponent) = split-scientific(x, dataset-digits)
              return $#zero-num(str(mantissa), decimal-separator: ",", digits: dataset-digits) dot 10^#exponent$
            }
            // Eine gerundete Null trägt kein Minus
            let x = if float(round-half-up(x, dataset-digits)) == 0 { 0.0 } else { x }
            $#zero-num(x, decimal-separator: ",", round: (mode: "places", precision: dataset-digits, pad: has-decimals, direction: "nearest"))$
          }
        }),
      )
    },
  )]
