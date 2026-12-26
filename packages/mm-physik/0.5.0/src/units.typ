// Interne Helfer für Vorsätze, Einheiten und den Satz der Messwerttabelle.
// Erreichbar über `mm-physik.internal`; keine zugesicherte Schnittstelle.
#import "@preview/fancy-units:0.1.1": unit as fancy-unit
#import "@preview/zero:0.5.0": num as zero-num
#import "internal/check.typ": fail, check-value, show-value
#import "rounding.typ": round-half-up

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

// Einheiten, die einen Vorsatz tragen können.
#let prefixable-units = (
  "m", "g", "s", "A", "K", "mol", "cd", "Hz", "N", "Pa", "J", "W", "C", "V", "F", "ohm", "Ω", "Ω", "S", "Wb", "T", "H",
  "lm", "lx", "Bq", "Gy", "Sv", "eV", "Wh", "Ah", "VA", "l", "L", "bar", "cal",
)

// Weitere bekannte Einheiten. Sie sehen zum Teil aus wie Vorsatz und Einheit
// (min, ha, PS, pH), sind aber keine.
#let plain-units = (
  "kg", "min", "h", "d", "a", "rad", "sr", "t", "u", "ha", "PS", "pH", "dB", "atm", "Torr", "mmHg", "°C", "°", "%", "‰",
)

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

/// Einheit als Text: Text bleibt, einfacher Inhalt (`[m/s]`) wird zu Text,
/// alles andere (`$Omega$`) liefert `none`.
///
/// - unit (str, content, none): Einheit
/// -> str, none
#let unit-text(unit) = {
  if type(unit) == str { unit.trim() } else if type(unit) == content and unit.has("text") { unit.text.trim() } else { none }
}

/// Ist die Einheit zusammengesetzt (`"m/s"`, `"m²"`, `"N m"`)?
///
/// - unit (str, content, none): Einheit
/// -> bool
#let is-compound(unit) = {
  let source = unit-text(unit)
  source != none and source.match(regex("[/·⋅*^²³⁻¹\\s\\d]")) != none
}

/// Einzelne Einheiten einer zusammengesetzten Einheit ohne Hochzahlen:
/// `"g/cm³"` liefert `("g", "cm")`.
///
/// - unit (str, content, none): Einheit
/// -> array
#let unit-components(unit) = {
  if not is-compound(unit) { return () }
  unit-text(unit).split(regex("[/·⋅*^²³⁻¹\\s\\d()+\\-]+")).filter(part => part != "")
}

/// Trennt einen Vorsatz vom Anfang einer Einheit: nur, wenn der Rest eine
/// bekannte Einheit ist und die ganze Einheit nicht selbst schon eine ist.
/// Zusammengesetzte Einheiten bleiben ganz.
///
/// - unit (any): Einheit; nur Text wird zerlegt
/// -> array
#let split-unit-prefix(unit) = {
  if type(unit) == str and unit not in prefixable-units and unit not in plain-units {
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

/// Faktor des Vorsatzes für die Werte einer Reihe. Bei einer Einheit mit
/// Hochzahl gilt der Vorsatz mit: `prefix: "c"` vor `"m²"` ist 10⁻⁴.
///
/// - prefix (none, auto, str): Vorsatz
/// - unit (str, content, none): Einheit
/// -> int, float
#let prefix-scale(prefix, unit) = {
  let factor = prefix-factor(prefix)
  let source = unit-text(unit)
  if type(prefix) != str or is-power-prefix(prefix) or source == none { return factor }
  let found = source.match(regex("^[^/·⋅*^²³⁻¹\\s\\d]+(?:\\^?(\\d)|([²³]))"))
  if found == none { return factor }
  let power = if found.captures.at(0) != none { int(found.captures.at(0)) } else if found.captures.at(1) == "²" { 2 } else { 3 }
  calc.pow(float(factor), power)
}

/// Faktor von der angegebenen Einheit zur Basiseinheit: `"mA"` → 0,001,
/// `"g"` → 0,001 (Basiseinheit kg). Unverändert (1) bleiben zusammengesetzte
/// und unbekannte Einheiten sowie die in `fixed` genannten.
///
/// - prefix (none, auto, str): Vorsatz
/// - unit (str, content, none): Einheit
/// - fixed (array): Einheiten, die nicht umgerechnet werden
/// -> int, float
#let unit-scale(prefix, unit, fixed: ()) = {
  let source = unit-text(unit)
  let shown = if source == none { none } else if type(prefix) == str and not is-power-prefix(prefix) { prefix + source } else { source }
  if shown != none and shown in fixed { return if type(prefix) == str and is-power-prefix(prefix) { prefix-factor(prefix) } else { 1 } }
  let (factor, base) = split-unit-prefix(source)
  let mass = if base == "g" { 1e-3 } else { 1 }
  // Als Bruch 1/1000 gerechnet, damit keine Rundungsreste entstehen
  prefix-scale(prefix, unit) * factor * mass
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
  if base-unit != "" and base-unit not in prefixable-units { return (1, unit) }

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

/// Setzt eine Teiltabelle aus Datensätzen gleicher Länge.
///
/// - datasets (array): Datensätze
/// - row-height (auto, length): Zeilenhöhe
/// - header (none, array): Kopfzeile über den Wertespalten
/// - digits (int): Nachkommastellen, wenn der Datensatz keine eigenen nennt
/// -> content
#let render-measurement-table(
  datasets,
  row-height: auto,
  header: none,
  digits: 2,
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
            // Eine gerundete Null trägt kein Minus
            let x = if float(round-half-up(x, dataset-digits)) == 0 { 0.0 } else { x }
            $#zero-num(x, decimal-separator: ",", round: (mode: "places", precision: dataset-digits, pad: has-decimals, direction: "nearest"))$
          }
        }),
      )
    },
  )]
