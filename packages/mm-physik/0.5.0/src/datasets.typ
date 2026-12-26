// Datensätze und Messwerttabelle.
#import "rounding.typ": clean-number
#import "zufall.typ": random-deviations
#import "internal/check.typ": fail, check-named, check-type, check-not-empty, show-value
#import "units.typ": check-prefix, unit-text, is-compound, unit-scale, convert-unit, split-unit-prefix, apply-auto-prefix, render-measurement-table

// Vorgabe von `prefix` in `berechnung`. Eigener Wert statt `auto`, damit ein
// ausdrücklich geschriebenes `prefix: auto` davon zu unterscheiden ist.
#let by-unit = metadata("by-unit")

/// Legt eine Messreihe an: eine Zeile der Messwerttabelle, zugleich Eingabe
/// für `berechnung`, die Regressionen und `graphen` aus `mm-mathe`.
///
/// Das Ergebnis ist ein Dictionary mit den Schlüsseln `name`, `unit`,
/// `prefix`, `values` und `digits`.
///
/// ```typ
/// #let t = datensatz((0, 1, 2, 3), name: "Zeit", unit: "s")
/// #let s = datensatz((0, 1.2, 4.8, 10.8), name: "Weg", unit: "m")
/// #messwerttabelle(t, s)
/// ```
///
/// - values (array): Messwerte als Zahlen; `none` oder Inhalt ergibt eine leere bzw. frei gesetzte Zelle
/// - name (str, content, none): Bezeichnung im Tabellenkopf
/// - unit (str, content, none): Einheit, zum Beispiel `"m/s"` oder `$Omega$`
/// - prefix (none, auto, str): SI-Vorsatz vor der Einheit: `none` = keiner, `auto` = das Paket wählt ihn passend zu den Werten, sonst `"k"`, `"m"`, `"u"` … oder eine Zehnerpotenz wie `"e14"`
/// - digits (auto, int): Nachkommastellen; `auto` übernimmt den Wert der Tabelle
/// - ..unknown (arguments): fängt unbekannte Namen ab, nimmt nichts an
/// -> dictionary
#let datensatz(values, name: none, unit: none, prefix: none, digits: auto, ..unknown) = {
  if unknown.pos().len() > 0 {
    fail(
      "mm-physik",
      "datensatz",
      str(unknown.pos().len() + 1)
        + " Positionsargumente, erlaubt ist eines – Name und Einheit benannt schreiben: `datensatz(values, name: …, unit: …)`",
    )
  }
  check-named(
    "mm-physik",
    "datensatz",
    unknown,
    allowed: ("name", "unit", "prefix", "digits"),
  )
  check-type("mm-physik", "datensatz", "values", values, array, example: "datensatz((0, 1.5, 3), name: \"Zeit\", unit: \"s\")")
  check-type("mm-physik", "datensatz", "name", name, (str, content, none))
  check-not-empty("mm-physik", "datensatz", "name", name, "keine Bezeichnung")
  check-not-empty("mm-physik", "datensatz", "unit", unit, "keine Einheit")
  check-type("mm-physik", "datensatz", "unit", unit, (str, content, none), example: "\"m/s\"")
  check-prefix("datensatz", prefix, allowed: (none, auto))
  check-type("mm-physik", "datensatz", "digits", digits, (int, auto))

  (
    name: name,
    unit: unit,
    prefix: prefix,
    values: values,
    digits: digits,
  )
}

/// Legt eine leere Messreihe an, in die Schülerinnen und Schüler ihre Werte
/// eintragen. Das Ergebnis hat dieselben Schlüssel wie bei `datensatz`.
///
/// ```typ
/// #messwerttabelle(
///   messdaten(5, name: "Zeit", unit: "s"),
///   messdaten(5, name: "Weg", unit: "m"),
/// )
/// ```
///
/// - count (int): Anzahl der leeren Zellen
/// - name (str, content, none): Bezeichnung im Tabellenkopf
/// - unit (str, content, none): Einheit
/// - prefix (none, str): SI-Vorsatz vor der Einheit; `none` = keiner
/// - ..unknown (arguments): fängt unbekannte Namen ab, nimmt nichts an
/// -> dictionary
#let messdaten(count, name: none, unit: none, prefix: none, ..unknown) = {
  if unknown.pos().len() > 0 {
    fail(
      "mm-physik",
      "messdaten",
      str(unknown.pos().len() + 1)
        + " Positionsargumente, erlaubt ist eines – Name und Einheit benannt schreiben: `messdaten(count, name: …, unit: …)`",
    )
  }
  check-named(
    "mm-physik",
    "messdaten",
    unknown,
    allowed: ("name", "unit", "prefix"),
  )
  check-type("mm-physik", "messdaten", "count", count, int, example: "messdaten(5, name: \"Zeit\", unit: \"s\")")
  check-type("mm-physik", "messdaten", "name", name, (str, content, none))
  check-not-empty("mm-physik", "messdaten", "name", name, "keine Bezeichnung")
  check-not-empty("mm-physik", "messdaten", "unit", unit, "keine Einheit")
  check-type("mm-physik", "messdaten", "unit", unit, (str, content, none), example: "\"m/s\"")
  check-prefix("messdaten", prefix, allowed: (none,))

  (
    name: name,
    unit: unit,
    prefix: prefix,
    values: (count * ("",)),
    digits: auto,
  )
}

/// Berechnet eine Messreihe aus einer oder mehreren anderen.
///
/// Die Formel rechnet durchgehend in SI-Einheiten: Jeder Wert wird vorher aus
/// seiner Einheit umgerechnet (`"mA"` in A, `"cm²"` in m², `"min"` in s,
/// `"km/h"` in m/s, `"g/cm³"` in kg/m³, `"kWh"` in J), das Ergebnis danach aus
/// der SI-Einheit in `unit`. Eine physikalisch richtige Formel braucht deshalb
/// nie einen Umrechnungsfaktor: Weg in m durch Zeit in s mit `unit: "km/h"` ist
/// einfach `(s, t) => s / t`. Ein eigener Faktor wie 3,6 oder 60 rechnet doppelt.
///
/// Nicht umgerechnet werden `"°C"`, `"pH"`, `"dB"`, `"%"` und unbekannte
/// Einheiten. In einer zusammengesetzten Einheit zählen solche Teile als 1, die
/// bekannten werden umgerechnet: `"Klicks/min"` in Klicks/s. In `"J/(g·°C)"` ist
/// `°C` damit eine Temperaturdifferenz. Winkel
/// in `"°"` kommen im Bogenmaß an, passend zu `calc.sin`. `"a"` sind 365,25 Tage,
/// `"cal"` sind 4,184 J. Zusammengesetzte Einheiten bekommen keinen automatischen
/// Vorsatz. Leere Zellen der Eingabe ergeben leere Zellen im Ergebnis.
///
/// ```typ
/// #let t = datensatz((1, 2, 3, 4), name: "Zeit", unit: "s")
/// #let s = datensatz((2, 8, 18, 32), name: "Weg", unit: "m")
/// #let v = berechnung((s, t) => s / t, datasets: (s, t), name: "Tempo", unit: "m/s")
/// #messwerttabelle(t, s, v)
///
/// // dieselbe Formel, Ergebnis 7,2 bis 28,8 km/h
/// #let v = berechnung((s, t) => s / t, datasets: (s, t), name: "Tempo", unit: "km/h")
/// ```
///
/// - formula (function): Rechenvorschrift mit je einem Argument pro Datensatz, zum Beispiel `(s, t) => s / t`
/// - datasets (array): ein bis fünf Datensätze, deren Werte die Formel der Reihe nach bekommt
/// - name (str, content, none): Bezeichnung im Tabellenkopf
/// - unit (str, content, none): Zieleinheit der berechneten Werte
/// - prefix (auto, none, str): SI-Vorsatz der Zieleinheit. Ohne Angabe bleibt ein Vorsatz in `unit` stehen (`"kWh"`), eine Einheit ohne Vorsatz (`"W"`) bekommt einen passenden; `auto` = das Paket wählt ihn immer passend zu den Werten, auch statt `"kWh"`; `none` = keiner, sonst `"k"`, `"m"`, `"u"` … oder `"e14"`
/// - error (ratio): zufälliger relativer Fehler, um Messwerte zu simulieren: `5%` streut jeden Wert um höchstens ±5 %
/// - seed (int): Startwert für `error`; ein anderer Wert ergibt andere Abweichungen
/// - digits (auto, int): Nachkommastellen; `auto` übernimmt den Wert der Tabelle
/// - ..unknown (arguments): fängt unbekannte Namen ab, nimmt nichts an
/// -> dictionary
#let berechnung(
  formula,
  datasets: (),
  name: none,
  unit: none,
  prefix: by-unit,
  error: 0%,
  seed: 1,
  digits: auto,
  ..unknown,
) = {
  if unknown.pos().len() > 0 {
    fail(
      "mm-physik",
      "berechnung",
      str(unknown.pos().len() + 1)
        + " Positionsargumente, erlaubt ist eines – die Formel zuerst, alles andere benannt: `berechnung(formula, datasets: (…), name: …, unit: …)`",
    )
  }
  check-named(
    "mm-physik",
    "berechnung",
    unknown,
    allowed: ("datasets", "name", "unit", "prefix", "error", "seed", "digits"),
  )
  check-type(
    "mm-physik",
    "berechnung",
    "formula",
    formula,
    function,
    example: "berechnung((s, t) => s / t, datasets: (s, t), name: \"Tempo\", unit: \"m/s\")",
  )
  if type(datasets) == dictionary {
    fail("mm-physik", "berechnung", "`datasets` erwartet eine Liste, bekam einen einzelnen Datensatz – `datasets: (d,)` schreiben")
  }
  check-type("mm-physik", "berechnung", "datasets", datasets, array, example: "(s, t)")
  if datasets.len() == 0 {
    fail("mm-physik", "berechnung", "`datasets` ist leer – mindestens einen Datensatz angeben, zum Beispiel `datasets: (t,)`")
  }
  if datasets.len() > 5 {
    fail("mm-physik", "berechnung", str(datasets.len()) + " Datensätze in `datasets`, erlaubt sind höchstens 5 – die Rechnung in zwei Schritte teilen")
  }
  for dataset in datasets {
    if type(dataset) != dictionary or "values" not in dataset {
      fail(
        "mm-physik",
        "berechnung",
        "Eintrag `" + show-value(dataset) + "` in `datasets` ist kein Datensatz – Datensätze mit `datensatz`, `messdaten` oder `berechnung` anlegen",
      )
    }
  }
  check-type("mm-physik", "berechnung", "name", name, (str, content, none))
  check-not-empty("mm-physik", "berechnung", "name", name, "keine Bezeichnung")
  check-not-empty("mm-physik", "berechnung", "unit", unit, "keine Einheit")
  check-type("mm-physik", "berechnung", "unit", unit, (str, content, none), example: "\"m/s\"")
  // Ein in `unit` geschriebener Vorsatz bleibt stehen
  if prefix == by-unit {
    let source = unit-text(unit)
    prefix = if source == "kg" or split-unit-prefix(source).at(0) != 1 { none } else { auto }
  }
  check-prefix("berechnung", prefix, allowed: (auto, none))
  check-type("mm-physik", "berechnung", "error", error, ratio, example: "5%")
  check-type("mm-physik", "berechnung", "seed", seed, int)
  check-type("mm-physik", "berechnung", "digits", digits, (int, auto))

  let auto-prefix = prefix == auto and not is-compound(unit) and (unit == none or unit-text(unit) != none)

  // Leere Zellen (zum Ausfüllen) und frei gesetzter Inhalt sind keine Zahlen.
  let is-blank(value) = value == none or value == "" or type(value) == content

  // Schritt 1: Eingabewerte in SI-Einheiten umrechnen
  let inputs = datasets.map(dataset => {
    let factor = unit-scale(dataset.at("prefix", default: none), dataset.at("unit", default: none))
    // 15 Ziffern: Beim Zurückrechnen (Schritt 3 rundet auf 13) bleibt 7 genau 7
    dataset.values.map(value => if is-blank(value) { none } else if factor == 1 { value } else { clean-number(value * factor, significant: 15) })
  })

  // Schritt 2: Formel anwenden; eine leere Zelle der Eingabe bleibt leer
  let results = ()
  for i in range(inputs.at(0).len()) {
    let arguments = inputs.map(values => values.at(i, default: none))
    if none in arguments {
      results.push(none)
    } else {
      results.push(formula(..arguments))
    }
  }

  // Schritt 3: Ergebnis in die Zieleinheit umrechnen
  let target-factor = unit-scale(prefix, unit)
  results = results.map(value => if value == none { none } else { clean-number(value / target-factor) })

  // Schritt 4: zufälliger Fehler
  if error != 0% {
    let deviations = random-deviations(results.len(), repr((name, unit, results)), seed)
    results = results.zip(deviations).map(((value, deviation)) => if value == none { none } else { value * (1 + deviation * (error / 100%)) })
  }

  // Schritt 5: automatischer Vorsatz (ohne Einheit steht er allein, wie bisher)
  if auto-prefix {
    let smallest = none
    for value in results {
      if value == none or type(value) == content {
        continue
      }
      if calc.abs(value) != 0 {
        if smallest == none or calc.abs(value) < smallest {
          smallest = calc.abs(value)
        }
      }
    }

    if smallest != none {
      let (factor, new-unit) = convert-unit(smallest, if unit == none { "" } else { unit-text(unit) })
      if new-unit != none and new-unit != "" and factor != 1 {
        results = results.map(value => {
          if value == none or type(value) == content {
            return value
          }
          return clean-number(value / factor)
        })
        unit = new-unit
      }
    }
  }

  (
    name: name,
    unit: unit,
    // Ein automatisch gewählter Vorsatz steckt schon in `unit` und `values`.
    prefix: if prefix == auto { none } else { prefix },
    values: results,
    digits: digits,
    // Berechnete Werte zeigt die Tabelle mit mindestens drei geltenden Ziffern
    computed: true,
  )
}

/// Setzt Datensätze als Messwerttabelle: je Datensatz eine Zeile, vorn die
/// Bezeichnung mit Einheit.
///
/// Hat ein Datensatz mehr Werte als `count`, wird die Tabelle in mehrere
/// Teiltabellen untereinander geteilt.
///
/// ```typ
/// #let t = datensatz((0, 1, 2, 3), name: "Zeit", unit: "s")
/// #let s = datensatz((0, 1.2, 4.8, 10.8), name: "Weg", unit: "m")
/// #messwerttabelle(t, s)
/// ```
///
/// - count (auto, int): höchstens so viele Wertespalten je Teiltabelle; `auto` = alle Werte in einer Tabelle
/// - row-height (auto, length): Zeilenhöhe
/// - header (none, array): Kopfzeile über den Wertespalten, je Spalte ein Eintrag
/// - width (relative, auto): Breite der Tabelle
/// - digits (auto, int): Nachkommastellen für Datensätze ohne eigene Angabe; `auto` = eingegebene Werte wie der genaueste der Reihe, berechnete mit mindestens zwei Stellen und drei geltenden Ziffern; unter 0,0001 in wissenschaftlicher Schreibweise
/// - ..args (arguments): die Datensätze als Positionsargumente (aus `datensatz`, `messdaten`, `berechnung`); benannte Argumente nimmt der Sink nicht an
/// -> content
#let messwerttabelle(count: auto, row-height: auto, header: none, width: 100%, digits: auto, ..args) = {
  check-named(
    "mm-physik",
    "messwerttabelle",
    args,
    allowed: ("count", "row-height", "header", "width", "digits"),
  )
  let datasets = args.pos()
  if datasets.len() == 0 {
    fail("mm-physik", "messwerttabelle", "kein Datensatz – mindestens einen übergeben, zum Beispiel `messwerttabelle(t, s)`")
  }
  for dataset in datasets {
    if type(dataset) == array {
      fail(
        "mm-physik",
        "messwerttabelle",
        "Positionsargument ist eine Liste – Datensätze einzeln übergeben: `messwerttabelle(a, b)` oder `messwerttabelle(..liste)`",
      )
    }
    if type(dataset) == int {
      fail(
        "mm-physik",
        "messwerttabelle",
        "Positionsargument `" + str(dataset) + "` ist kein Datensatz – die Spaltenzahl steht in `count: " + str(dataset) + "`",
      )
    }
    if type(dataset) != dictionary or "values" not in dataset {
      fail(
        "mm-physik",
        "messwerttabelle",
        "Positionsargument `" + show-value(dataset) + "` ist kein Datensatz – Datensätze mit `datensatz`, `messdaten` oder `berechnung` anlegen",
      )
    }
  }
  check-type("mm-physik", "messwerttabelle", "count", count, (int, auto))
  if count != auto and count < 1 {
    fail("mm-physik", "messwerttabelle", "`count: " + str(count) + "` ist kleiner als 1 – mindestens eine Wertespalte je Teiltabelle, zum Beispiel `count: 5`")
  }
  check-type("mm-physik", "messwerttabelle", "row-height", row-height, (length, auto, relative, ratio, fraction), example: "1cm")
  check-type("mm-physik", "messwerttabelle", "header", header, (array, none), example: "([1], [2], [3])")
  check-type("mm-physik", "messwerttabelle", "width", width, (ratio, length, relative, auto), example: "100%")
  check-type("mm-physik", "messwerttabelle", "digits", digits, (int, auto))

  // Automatischen Vorsatz anwenden
  datasets = datasets.map(dataset => {
    if dataset.at("prefix", default: none) == auto {
      let (values, unit) = apply-auto-prefix(dataset.values, dataset.at("unit", default: none))
      dataset.values = values
      dataset.unit = unit
      dataset.prefix = none
    }
    dataset
  })

  // Alle Datensätze auf die Länge des längsten bringen
  let column-count = if count == auto { datasets.at(0).values.len() } else { count }
  let longest = calc.max(..datasets.map(dataset => dataset.values.len()))
  if longest == 0 {
    fail("mm-physik", "messwerttabelle", "die Datensätze haben keine Werte – mindestens einen Wert angeben")
  }
  if column-count < 1 {
    fail("mm-physik", "messwerttabelle", "der erste Datensatz hat keine Werte – ihm Werte geben oder die Spaltenzahl mit `count: 5` festlegen")
  }
  if header != none and header.len() > calc.min(column-count, longest) {
    fail(
      "mm-physik",
      "messwerttabelle",
      "`header` hat " + str(header.len()) + " Einträge, die Tabelle aber nur " + str(calc.min(column-count, longest)) + " Wertespalten – überzählige Einträge entfernen",
    )
  }
  datasets = datasets.map(dataset => {
    while dataset.values.len() < longest {
      dataset.values.push(none)
    }
    dataset
  })

  // In Teiltabellen mit höchstens `column-count` Spalten zerlegen
  let part-count = calc.ceil(longest / column-count)
  for part in range(part-count) {
    let rows = datasets.map(dataset => {
      dataset.values = dataset.values.chunks(column-count).at(part)
      dataset
    })
    block(width: width, render-measurement-table(rows, row-height: row-height, header: header, digits: digits))
  }
}
