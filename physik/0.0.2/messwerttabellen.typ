#import "@preview/fancy-units:0.1.1": qty, unit, add-macros
#import "@preview/zero:0.5.0": num as znum
#import "@schule/random:0.0.1": *

#add-macros(
  u: sym.mu,
  ohm: sym.Omega,
)

/// Definiert eine Datenreihe mit Messwerten für die Messwerttabelle.
///
/// - name (string): Bezeichnung der Datenreihe (erscheint im Tabellenkopf)
/// - einheit (string, content): Physikalische Einheit (z. B. `"m/s"` oder `$Omega$`)
/// - werte (array): Array von Messwerten als Zahlen
/// - prefix (string): SI-Präfix-Bezeichner (Standard `"1"` = kein Präfix, z. B. `"k"`, `"m"`)
/// - max-digits (int, none): Maximale Nachkommastellen; `none` übernimmt globalen Wert
/// - auto-einheit (bool): Automatische Einheitenskalierung aktivieren
/// -> dictionary
#let datensatz(name, einheit, werte, prefix: "1", max-digits: none, auto-einheit: false) = {
  // Wenn ein expliziter prefix gesetzt ist, deaktiviere auto-einheit
  if prefix != "1" {
    auto-einheit = false
  }
  
  // Werte speichern (auto-einheit wird später in apply_auto_einheit angewendet)
  let result = (
    name: name,
    einheit: einheit,
    prefix: prefix,
    werte: werte,
    auto-einheit: auto-einheit,  // Temporär speichern
    max-digits: max-digits,
  )
  
  result
}

/// Definiert eine leere Datenreihe für Schüler-Eintragungen.
///
/// - name (string): Bezeichnung der Datenreihe (erscheint im Tabellenkopf)
/// - einheit (string, content): Physikalische Einheit
/// - anzahl-messwerte (int): Anzahl der leeren Zeilen für Schülereintragungen
/// - prefix (string): SI-Präfix-Bezeichner (Standard `"1"` = kein Präfix)
/// -> dictionary
#let messdaten(name, einheit, anzahl-messwerte, prefix: "1") = (
  name: name,
  einheit: einheit,
  prefix: prefix,
  werte: (anzahl-messwerte * ("",)),
)

#let multiplikatoren = (
  "Q": 1e30,   // Quetta
  "R": 1e27,   // Ronna
  "Y": 1e24,   // Yotta
  "Z": 1e21,   // Zetta
  "E": 1e18,   // Exa
  "P": 1e15,   // Peta
  "T": 1e12,   // Tera
  "G": 1e9,    // Giga
  "M": 1e6,    // Mega
  "k": 1e3,    // Kilo
  "": 1,
  "c": 1e-2,   // Zenti
  "m": 1e-3,   // Milli
  "u": 1e-6,   // Mikro (μ)
  "n": 1e-9,   // Nano
  "p": 1e-12,  // Piko
  "f": 1e-15,  // Femto
  "a": 1e-18,  // Atto
  "z": 1e-21,  // Zepto
  "y": 1e-24,  // Yokto
  "r": 1e-27,  // Ronto
  "q": 1e-30,  // Quekto
)

// Einheiten, die einen Vorsatz tragen können, und weitere bekannte Einheiten.
// Die zweite Liste sieht zum Teil aus wie Vorsatz und Einheit (min, ha, PS).
#let _vorsatz-einheiten = (
  "m", "g", "s", "A", "K", "mol", "cd", "Hz", "N", "Pa", "J", "W", "C", "V", "F", "ohm", "Ohm", "Ω", "Ω", "S", "Wb",
  "T", "H", "lm", "lx", "Bq", "Gy", "Sv", "eV", "Wh", "Ah", "VA", "l", "L", "bar", "cal", "B", "Bit", "bit",
)
#let _feste-einheiten = (
  "kg", "min", "h", "d", "a", "rad", "sr", "t", "u", "ha", "PS", "pH", "dB", "atm", "Torr", "mmHg", "°C", "°", "%", "‰",
)

// Trennt einen Vorsatz ab, wenn der Rest eine bekannte Einheit ist und die
// ganze Einheit nicht selbst schon eine ist: "mA" → (0.001, "A"), "min" → (1, "min").
#let _vorsatz-trennen(einheit) = {
  if type(einheit) == str and einheit not in _vorsatz-einheiten and einheit not in _feste-einheiten {
    let einheit = einheit.replace(regex("^[µμ]"), "u")
    for (vorsatz, faktor) in multiplikatoren + (h: 1e2, d: 1e-1) {
      if vorsatz != "" and einheit.starts-with(vorsatz) and einheit.slice(vorsatz.len()) in _vorsatz-einheiten {
        return (faktor, einheit.slice(vorsatz.len()))
      }
    }
  }
  (1, einheit)
}

// Teile einer Einheit mit Hochzahl: "g/cm^3" → (("g", 1), ("cm", -3)).
#let _einheit-teile(einheit) = {
  let quelle = einheit.replace(regex("\\^\\((-?\\d+)\\)"), m => "^" + m.captures.at(0))
  let (nenner, klammer) = (false, false)
  let teile = ()
  for treffer in quelle.matches(regex("([/·⋅*\\s()]*)([^/·⋅*\\s()^²³⁻¹\\d\\-]+)(?:\\^?(-?\\d+)|([²³]|⁻¹|⁻²|⁻³))?")) {
    let (davor, name, zahl, hoch) = treffer.captures
    if ")" in davor { (nenner, klammer) = (false, false) }
    if "/" in davor { (nenner, klammer) = (true, "(" in davor) } else if not klammer { nenner = false }
    let potenz = if zahl != none { int(zahl) } else if hoch == none { 1 } else { ("²": 2, "³": 3, "⁻¹": -1, "⁻²": -2, "⁻³": -3).at(hoch) }
    teile.push((name, if nenner { -potenz } else { potenz }))
  }
  teile
}

// Faktor von einer Einheit zur Basiseinheit, Hochzahlen und Nenner mitgerechnet:
// "mA" → 0.001, "m/s" → 1, "g" → 0.001 (kg), "cm²" → 0.0001.
#let _einheit-faktor(einheit) = {
  if type(einheit) != str { return 1 }
  let faktor = 1
  for (name, potenz) in _einheit-teile(einheit) {
    let (wert, basis) = _vorsatz-trennen(name)
    // Basiseinheit der Masse ist kg
    if basis == "g" { wert *= 1e-3 }
    if wert != 1 { faktor = if potenz > 0 { faktor * calc.pow(wert, potenz) } else { faktor / calc.pow(wert, -potenz) } }
  }
  faktor
}

// Ein Vorsatz gilt mit der Hochzahl der Einheit dahinter: "c" vor "m²" ist 10^-4.
#let _vorsatz-potenz(faktor, einheit) = {
  if type(einheit) != str or faktor == 1 { return faktor }
  let teile = _einheit-teile(einheit)
  if teile.len() == 0 or teile.first().at(1) <= 1 { faktor } else { calc.pow(float(faktor), teile.first().at(1)) }
}

/// Zehnerpotenz als Präfix, zum Beispiel `"e14"`?
#let ist-potenz-praefix(prefix) = type(prefix) == str and prefix.match(regex("^e-?\d+$")) != none

/// Einheit mit vorangestelltem Präfix: `"m"` und `"A"` → `"mA"`.
#let einheit-mit-praefix(prefix, einheit) = {
  if type(prefix) != str or prefix in ("1", "") or ist-potenz-praefix(prefix) or einheit in (none, "") { return einheit }
  if type(einheit) == str { prefix + einheit } else { [#prefix#einheit] }
}

/// Faktor eines Präfixes (`"1"` → 1, `"k"` → 1000, `"e14"` → 10^14) vor einer Einheit.
#let praefix-faktor(prefix, einheit) = {
  let faktor = if type(prefix) != str or prefix == "1" { 1 } else if ist-potenz-praefix(prefix) {
    return calc.pow(10.0, int(prefix.slice(1)))
  } else { multiplikatoren.at(prefix, default: 1) }
  _vorsatz-potenz(faktor, einheit)
}

// Funktion zur Umrechnung der Einheit
#let umrechnungseinheit(wert, einheit) = {
  // Debug: Prüfe Eingabewerte
  if type(wert) != float and type(wert) != int {
    return (1, einheit)
  }
  if calc.abs(wert) == 0 {
    return (1, einheit)
  }

  let basis_einheit = einheit
  let aktueller_prefix_wert = 1

  if type(einheit) == str and einheit != "" {
    if einheit == "kg" {
      // Große Massen bleiben in kg, kleine werden zu g, mg …
      if calc.abs(wert) >= 1 { return (1, einheit) }
      (aktueller_prefix_wert, basis_einheit) = (1e3, "g")
    } else {
      (aktueller_prefix_wert, basis_einheit) = _vorsatz-trennen(einheit)
    }
    // Zusammengesetzte und unbekannte Einheiten bekommen keinen Vorsatz,
    // Hekto und Dezi bleiben stehen
    if basis_einheit not in _vorsatz-einheiten or aktueller_prefix_wert in (1e2, 1e-1) { return (1, einheit) }
  }

  // Wert in Basiseinheit umrechnen
  let wert_in_basis = wert * aktueller_prefix_wert

  // Suche den besten Prefix für die Darstellung (von groß zu klein)
  let prefix_liste = (
    ("Q", 1e30),  // Quetta
    ("R", 1e27),  // Ronna
    ("Y", 1e24),  // Yotta
    ("Z", 1e21),  // Zetta
    ("E", 1e18),  // Exa
    ("P", 1e15),  // Peta
    ("T", 1e12),  // Tera
    ("G", 1e9),   // Giga
    ("M", 1e6),   // Mega
    ("k", 1e3),   // Kilo
    ("", 1),
    ("c", 1e-2),  // Zenti
    ("m", 1e-3),  // Milli
    ("u", 1e-6),  // Mikro
    ("n", 1e-9),  // Nano
    ("p", 1e-12), // Piko
    ("f", 1e-15), // Femto
    ("a", 1e-18), // Atto
    ("z", 1e-21), // Zepto
    ("y", 1e-24), // Yokto
    ("r", 1e-27), // Ronto
    ("q", 1e-30), // Quekto
  )

  for (prefix_key, prefix_value) in prefix_liste {
    let neuer_wert = calc.round(calc.abs(wert_in_basis) / prefix_value, digits: 9)
    if neuer_wert >= 1 and neuer_wert < 1000 {
      let neue_einheit = if prefix_key == "" { basis_einheit } else { prefix_key + basis_einheit }
      return (prefix_value / aktueller_prefix_wert, neue_einheit)
    }
  }

  // Fallback: Wenn keine passende Einheit gefunden wurde, nutze Basiseinheit ohne Präfix
  // (Dies tritt bei sehr großen oder sehr kleinen Zahlen auf)
  return (1 / aktueller_prefix_wert, basis_einheit)
}

// Hilfsfunktion: Automatische Einheitenumrechnung für ein Array von Werten
#let auto_einheit_anwenden(werte, einheit) = {
  // Nur bei String-Einheiten anwenden
  if type(einheit) != str {
    return (werte, einheit)
  }
  
  // Finde den kleinsten nicht-null Wert
  let min-wert = none
  for wert in werte {
    if type(wert) != content and wert != none and calc.abs(wert) != 0 {
      if min-wert == none or calc.abs(wert) < min-wert {
        min-wert = calc.abs(wert)
      }
    }
  }

  // Wenn ein minimaler Wert gefunden wurde, rechne um
  if min-wert != none {
    let (faktor, neue_einheit) = umrechnungseinheit(min-wert, einheit)
    if neue_einheit != none and neue_einheit != "" and faktor != 1 {
      let neue_werte = werte.map(wert => {
        if type(wert) == content or wert == none {
          return wert
        }
        return wert / faktor
      })
      return (neue_werte, neue_einheit)
    }
  }
  
  // Keine Änderung
  return (werte, einheit)
}

// Funktion zur Berechnung der Anzahl der Nachkommastellen
#let count_decimal_places(wert) = {
  if type(wert) == content {
    return 0
  }
  let wert_str = str(wert)
  if wert_str.contains(".") {
    wert_str.split(".").at(1).len()
  } else {
    0
  }
}

/// Definiert eine berechnete Datenreihe aus einem oder mehreren Eingabe-Datensätzen.
///
/// Die `formel` wird mit den Rohwerten (in Basiseinheiten) aufgerufen und das Ergebnis
/// wird anschließend in die Zieleinheit umgerechnet. Unterstützt bis zu fünf Eingabe-Datensätze.
///
/// Achtung bei Blättern aus älteren Versionen: Die Eingabewerte werden schon vor
/// der Formel in Basiseinheiten umgerechnet (`"uC"` → C, `"mA"` → A). Eine Formel,
/// die selbst noch mit `1e-6` o. Ä. umrechnet, rechnet dadurch doppelt. Einheiten
/// mit `/`, `^`, `·`, `²`, `³` (z. B. `"C^2/m^2"`) werden Teil für Teil mit ihren
/// Hochzahlen umgerechnet und bekommen keinen automatischen Vorsatz.
///
/// - name (string): Bezeichnung der Datenreihe
/// - einheit (string, content): Zieleinheit der berechneten Werte
/// - datensaetze (array, dictionary): Ein Datensatz oder ein Array von Datensätzen als Eingabe
/// - formel (function): Berechnungsfunktion `(wert1, ...) => ergebnis`
/// - prefix (string): SI-Präfix für die Zieleinheit (Standard `"1"` = kein Präfix)
/// - auto-einheit (bool): Automatische Einheitenskalierung des Ergebnisses
/// - fehler (ratio): Zufälliger relativer Fehler für Simulationszwecke (z. B. `5%`)
/// - max-digits (int, none): Maximale Nachkommastellen; `none` übernimmt globalen Wert
/// -> dictionary
#let berechnung(name, einheit, datensaetze, formel, prefix: "1", auto-einheit: true, fehler: 0, max-digits: none) = {
  // Prüfe, ob die Einheit zusammengesetzt ist (enthält /, ·, ^, ², ³)
  let ist_zusammengesetzt = type(einheit) == str and (
    einheit.contains("/") or 
    einheit.contains("·") or 
    einheit.contains("^") or
    einheit.contains("²") or
    einheit.contains("³")
  )
  
  // Deaktiviere auto-einheit bei zusammengesetzten Einheiten (außer expliziter prefix ist gesetzt)
  if ist_zusammengesetzt and prefix == "1" {
    auto-einheit = false
  }
  
  // Wenn ein expliziter prefix gesetzt ist, deaktiviere auto-einheit
  if prefix != "1" {
    auto-einheit = false
  }
  
  // Unterstützung für einzelnen Datensatz (Rückwärtskompatibilität)
  let datensatz_liste = if type(datensaetze) == array { datensaetze } else { (datensaetze,) }

  // Schritt 1: Alle Eingabewerte in Basiseinheiten umrechnen (VOR der Berechnung)
  let alle_umgerechneten_werte = ()

  for datensatz in datensatz_liste {
    let umgerechnete_werte = datensatz.werte.map(wert => {
      if wert == "" { return none }
      if type(wert) == content or wert == none {
        return wert
      }

      // Multiplikator für die Einheit des Datensatzes finden
      let datensatz_multiplikator = 1
      if datensatz.prefix != "1" {
        if datensatz.prefix.starts-with("e") {
          datensatz_multiplikator = calc.pow(10, int(datensatz.prefix.slice(1)))
        } else if datensatz.prefix in multiplikatoren {
          datensatz_multiplikator = multiplikatoren.at(datensatz.prefix)
        }
      }

      datensatz_multiplikator = _vorsatz-potenz(datensatz_multiplikator, datensatz.einheit) * _einheit-faktor(datensatz.einheit)

      return wert * datensatz_multiplikator
    })
    alle_umgerechneten_werte.push(umgerechnete_werte)
  }

  // Schritt 2: Formel anwenden (arbeitet mit Basiseinheiten)
  let neue_werte = ()

  // Bestimme die Anzahl der Werte (sollte für alle Datensätze gleich sein)
  let anzahl_werte = alle_umgerechneten_werte.at(0).len()

  for i in range(anzahl_werte) {
    // Extrahiere die i-ten Werte aus allen Datensätzen
    let parameter_werte = ()
    let hat_leeren_wert = false

    for j in range(alle_umgerechneten_werte.len()) {
      let wert = alle_umgerechneten_werte.at(j).at(i)
      if type(wert) == content or wert == none {
        hat_leeren_wert = true
        break
      }
      parameter_werte.push(wert)
    }

    // Wenn einer der Parameter leer ist, überspringe diese Berechnung
    if hat_leeren_wert {
      neue_werte.push(none)
    } else {
      // Rufe die Formel mit allen Parametern auf
      if parameter_werte.len() == 1 {
        neue_werte.push(formel(parameter_werte.at(0)))
      } else if parameter_werte.len() == 2 {
        neue_werte.push(formel(parameter_werte.at(0), parameter_werte.at(1)))
      } else if parameter_werte.len() == 3 {
        neue_werte.push(formel(parameter_werte.at(0), parameter_werte.at(1), parameter_werte.at(2)))
      } else if parameter_werte.len() == 4 {
        neue_werte.push(formel(parameter_werte.at(0), parameter_werte.at(1), parameter_werte.at(2), parameter_werte.at(3)))
      } else if parameter_werte.len() == 5 {
        neue_werte.push(formel(parameter_werte.at(0), parameter_werte.at(1), parameter_werte.at(2), parameter_werte.at(3), parameter_werte.at(4)))
      } else {
        // Fallback für mehr Parameter - kann bei Bedarf erweitert werden
        panic("Zu viele Parameter für die Formel. Maximal 5 Datensätze unterstützt.")
      }
    }
  }

  // Schritt 3: Ergebnis in Zieleinheit umrechnen (NACH der Berechnung)
  // Multiplikator für die Zieleinheit finden
  let ziel_multiplikator = 1
  if prefix != "1" {
    if prefix.starts-with("e") {
      ziel_multiplikator = calc.pow(10, int(prefix.slice(1)))
    } else if prefix in multiplikatoren {
      ziel_multiplikator = multiplikatoren.at(prefix)
    } else {
      ziel_multiplikator = float("1" + prefix)
    }
  }

  ziel_multiplikator = _vorsatz-potenz(ziel_multiplikator, einheit) * _einheit-faktor(einheit)

  // Ergebnis in Zieleinheit umrechnen
  neue_werte = neue_werte.map(w => if w == none { none } else { w / ziel_multiplikator })

  // Schritt 4: Fehler hinzufügen falls gewünscht
  if fehler != 0 {
    for (key, wert) in neue_werte.enumerate() {
      if wert != none { neue_werte.at(key) = wert * (1 + ((0.5 - rand(key)) * (fehler/1%) / 100)) }
    }
  }

  // Schritt 5: Automatische Einheitenumrechnung (optional)
  if auto-einheit {
    let min-wert = none
    for (key, wert) in neue_werte.enumerate() {
      if type(wert) == content or wert == none {
        continue
      }
      if calc.abs(wert) != 0 {
        if min-wert == none or calc.abs(wert) < min-wert {
          min-wert = calc.abs(wert)
        }
      }
    }

    if min-wert != none {
      let (faktor, neue_einheit) = umrechnungseinheit(min-wert, einheit)
      // Debug: Prüfe ob neue_einheit gültig ist
      if neue_einheit != none and neue_einheit != "" and faktor != 1 {
        neue_werte = neue_werte.map(wert => {
          if type(wert) == content or wert == none {
            return wert
          }
          return wert / faktor
        })
        einheit = neue_einheit
      }
    }
  }
  (
    name: name,
    einheit: einheit,
    werte: neue_werte,
    prefix: prefix,
    max-digits: max-digits,
  )
}

// Einheit im Tabellenkopf. prefix "e14" steht für den Faktor 10^14, ein
// führendes "u" für Mikro (fancy-units gab "e14Hz" und "uC" sonst wörtlich aus).
#let _kopf-einheit(prefix, einheit) = {
  let mikro(s) = if type(s) == str and s.len() > 1 and s.starts-with("u") { "µ" + s.slice(1) } else { s }
  if prefix == "1" {
    unit(per-mode: "fraction")[#mikro(einheit)]
  } else if prefix.starts-with("e") {
    [$10^(#prefix.slice(1))$ #unit(per-mode: "fraction")[#mikro(einheit)]]
  } else {
    unit(per-mode: "fraction")[#mikro(prefix + einheit)]
  }
}

// Funktion zur Erstellung der Tabelle mit Styling für mehrere Datensätze
#let p_messwerttabelle(
  datensatze,
  row-height: auto,
  header: none,
  max-digits: 2,
) = [
  #import "@preview/tablex:0.0.9": *
  #tablex(
    stroke: 0.5pt,
    inset: 2.5mm,
    columns: (auto, ..(datensatze.at(0).werte.len()) * (1fr,)),
    rows: datensatze.len() * (row-height,),
    align: (left + horizon, ..(datensatze.at(0).werte.len()) * (center + horizon,)),
    map-cells: c => {
      if c.x == 0 {
        c.fill = rgb(255, 255, 255).darken(5%)
      }
      if header != none {
        if c.y == 0 {
          c.fill = rgb(255, 255, 255).darken(5%)
        }
      }
      c
    },

    // Kopfzeilen und Datenzeilen der Tabelle
    ..if header != none {
      while header.len() < datensatze.at(0).werte.len() {
        header.push([])
      }
      ([],) + header.map(c => strong(c))
    },

    ..for datensatz in datensatze {
      // Prüfen, ob irgendein Wert echte Nachkommastellen hat
      let has_decimals = false
      for wert in datensatz.werte {
        if type(wert) != content and wert != none {
          let wert_str = str(wert)
          if wert_str.contains(".") {
            let decimal_part = wert_str.split(".").at(1)
            // Prüfen, ob die Nachkommastellen nicht nur aus Nullen bestehen
            let only_zeros = true
            for char in decimal_part {
              if char != "0" {
                only_zeros = false
                break
              }
            }
            if not only_zeros {
              has_decimals = true
              break
            }
          }
        }
      }

      // Verwende max-digits aus dem Datensatz, falls vorhanden, sonst den globalen Wert
      let datensatz_max_digits = if "max-digits" in datensatz and datensatz.max-digits != none {
        datensatz.max-digits
      } else {
        max-digits
      }

      (
        (datensatz.name + if datensatz.einheit != none and datensatz.einheit != "" { 
          " in " + if type(datensatz.einheit) == content {
            // Bei content (z.B. $Omega$) direkt ausgeben ohne qty
            datensatz.einheit
          } else {
            // unit[] mit manuell kombiniertem Präfix statt qty[], um
            // fancy-units-Fehler zu vermeiden
            _kopf-einheit(datensatz.prefix, datensatz.einheit)
          } 
        }),
        ..datensatz.werte.map(x => {
          // Leere oder fehlende Zellen leer lassen, Content direkt ausgeben, Zahlen formatieren
          if x == none or x == "" { [] }
          else if type(x) == content { x }
          else { $#znum(x, decimal-separator: ",", round: (mode: "places", precision: datensatz_max_digits, pad: has_decimals, direction: "nearest"))$ }
        }),
      )
    },
  )]

/// Rendert eine Messwerttabelle aus einem oder mehreren Datensätzen.
///
/// Akzeptiert beliebig viele Datensätze als Positionsargumente.
/// Überschreitet die Anzahl der Werte `amount`, wird die Tabelle automatisch aufgeteilt.
///
/// ```typ
/// #let t = datensatz("Zeit", "s", (0, 1, 2, 3))
/// #let s = datensatz("Weg", "m", (0, 1.2, 4.8, 10.8))
/// #messwerttabelle(t, s)
/// ```
///
/// - ..args (array): Datensätze (erzeugt mit `datensatz()`, `messdaten()` oder `berechnung()`)
/// - amount (auto, int): Maximale Spaltenanzahl pro Teil-Tabelle
/// - row-height (auto, length): Zeilenhöhe (Standard `auto`)
/// - header (none, array): Manuelle Kopfzeilenbeschriftungen; `none` = keine extra Kopfzeile
/// - width (length, ratio): Gesamtbreite der Tabelle
/// - max-digits (int): Maximale Nachkommastellen für Zahlenwerte
/// -> content
#let messwerttabelle(..args, amount: auto, row-height: auto, header: none, width: 100%, max-digits: 2) = {
  // Extrahiere positionale Argumente
  let datensatze = args.pos()
  
  // Prüfe verschiedene Eingabe-Formate:
  // 1. Einzelner Datensatz: messwerttabelle(dataset)
  // 2. Array von Datensätzen: messwerttabelle((d1, d2, d3))
  // 3. Mehrere Datensätze: messwerttabelle(d1, d2, d3)
  
  if datensatze.len() == 1 {
    let first = datensatze.at(0)
    // Wenn ein einzelnes Argument ein Array ist, verwende es
    if type(first) == array {
      datensatze = first
    }
    // Wenn ein einzelnes Argument ein Dictionary mit "werte" ist, mache Array daraus
    else if type(first) == dictionary and "werte" in first {
      datensatze = (first,)
    }
  }
  // Wenn mehrere Argumente übergeben wurden, verwende sie direkt als Array
  // (bereits in datensatze durch args.pos())
  
  // Auto-Einheit auf alle Datensätze anwenden, falls aktiviert
  datensatze = datensatze.map(ds => {
    if "auto-einheit" in ds and ds.auto-einheit {
      let (neue_werte, neue_einheit) = auto_einheit_anwenden(ds.werte, ds.einheit)
      let result = ds
      result.werte = neue_werte
      result.einheit = neue_einheit
      result
    } else {
      ds
    }
  })
  
  // Prüfen, ob die Daten aufgeteilt werden müssen
  let teile = ()
  let max = 0
  let max-key = 0
  let max_wert_pro_tabelle = if amount == auto { datensatze.at(0).werte.len() } else { amount }
  for (key, daten) in datensatze.enumerate() {
    if daten.werte.len() > max {
      max = daten.werte.len()
      max-key = key
    }
  }

  for (key, daten) in datensatze.enumerate() {
    while datensatze.at(key).werte.len() < max {
      datensatze.at(key).werte.push(none)
    }
  }

  let chunks = for daten in datensatze {
    daten.werte.chunks(max_wert_pro_tabelle).map(d => datensatz(daten.name, daten.einheit, d, prefix: daten.prefix, max-digits: daten.at("max-digits", default: none)))
  }

  let chunks-num = calc.ceil(datensatze.at(0).werte.len() / max_wert_pro_tabelle)
  for i in range(0, chunks-num) {
    for j in range(0, datensatze.len()) {
      teile.push(chunks.at(i + j * chunks-num))
    }
  }

  teile = teile.chunks(datensatze.len())

  for teil in teile {
    block(width: width, p_messwerttabelle(teil, row-height: row-height, header: header, max-digits: max-digits))
  }
}
