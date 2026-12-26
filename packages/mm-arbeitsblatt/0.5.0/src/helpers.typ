// helpers.typ – Lücken, Arbeitsflächen, Spalten, Seitenumbrüche, QR-Codes,
// Links, Einheiten und die Zeichenfläche

#import "@preview/cetz:0.4.2": draw
#import "@preview/colorful-boxes:1.4.3": stickybox
#import "@preview/unify:0.8.1": num as unify-num, qty as unify-qty, unit as unify-unit
#import "@preview/mm-aufgaben:0.5.0" as aufgaben
#import "@preview/mm-aufgaben:0.5.0": has-solutions, is-print
#import "internal/check.typ": check-named, check-positional, check-type, check-value
#import "internal.typ": cetz-canvas, fail, normalize-unit, package-name, to-unit-text, unit-fractions, unknown-unit-code, zebra-qrcode

// Länge, Anteil und ihre Summe sind in Typst drei Typen.
#let is-relative(value) = type(value) in (length, ratio, relative)

// Lösungseintrag in der gewählten Farbe; ohne `accent` unverändert.
#let solution-text(accent, body) = if accent == auto { body } else { text(fill: accent, weight: "bold", body) }

/// Eine Lücke im Text: eine Linie, so breit wie der Inhalt oder so breit wie
/// `width`.
///
/// Ohne Lösungen bleibt die Linie leer. Sind Lösungen sichtbar (`solutions`
/// nicht `none`), steht der Inhalt auf der Linie.
///
/// Mit `width` sind alle Lücken gleich lang und verraten die Länge des
/// Lösungsworts nicht. Ist die Lösung länger, wird die Linie in Blatt und
/// Lösung so lang wie sie.
///
/// ```typ
/// Die Hauptstadt von Frankreich ist #luecke[Paris].
/// Der Wert ist #luecke(tight: true)[42].
/// Die Hauptstadt von Frankreich ist #luecke(width: 3cm)[Paris].
/// ```
///
/// - tight (bool): ohne den Einzug von 2em vor dem Inhalt; mit `width` ohne Wirkung
/// - width (auto, length): Länge der Linie; `auto` = so lang wie der Inhalt
/// - accent (auto, color): Farbe des Lösungsworts, zugleich fett; `auto` = wie der Text
/// - ..deprecated (arguments): fängt alte Namen ab, nimmt nichts an
/// - body (content): Lösungswort
/// -> content
#let luecke(tight: false, width: auto, accent: auto, ..deprecated, body) = {
  check-positional(package-name, "luecke", (none,) * 1 + deprecated.pos(), max: 1, hint: "nur der Inhalt der Lücke steht ohne Namen")
  check-named(
    package-name,
    "luecke",
    deprecated,
    renamed: (length: "width", len: "width", breite: "width", farbe: "accent"),
    allowed: ("tight", "width", "accent"),
  )
  check-type(package-name, "luecke", "tight", tight, bool)
  check-type(package-name, "luecke", "width", width, (auto, length), example: "3cm")
  check-type(package-name, "luecke", "accent", accent, (auto, color), example: "red")
  let entry = solution-text(accent, body)
  if width != auto {
    return context {
      let needed = measure(entry).width + 0.4em.to-absolute()
      // Die Linie liegt über `outset` unter dem Wort, das Wort bleibt auf der Zeile.
      box(
        width: calc.max(width.to-absolute(), needed),
        stroke: (bottom: 0.5pt),
        outset: (bottom: 0.3em),
        std.align(center, if has-solutions() { entry } else { hide(entry) }),
      )
    }
  }
  // Das Wort steht auf der Zeile, die Linie über `outset` darunter.
  box(stroke: (bottom: 0.5pt), outset: (bottom: 0.33em), {
    if not tight { h(2em) }
    context if has-solutions() { entry } else { hide(entry) }
  })
}

/// Inhalt, der nur mit sichtbaren Lösungen erscheint – etwa ausgefüllte
/// Tabellenwerte oder die Nummern einer Zuordnung.
///
/// Anders als `loesung[…]` steht der Inhalt an Ort und Stelle, nicht in einem
/// Lösungskasten. Ohne Lösungen bleibt der Platz frei, damit sich das Layout
/// zwischen Blatt und Lösung nicht verschiebt; mit `reserve: false` fällt er
/// weg (für Beschriftungen wie „2:"). Mit `fallback` steht im Blatt
/// stattdessen anderer Inhalt – etwa Schreiblinien, wo die Lösung einen Satz
/// zeigt.
///
/// ```typ
/// #table(columns: 3, [$x$], [1], [2], [$x^2$], lsg[1], lsg[4])
/// #lsg(fallback: liniert(2))[Die Graphen sind gespiegelt.]
/// ```
///
/// - reserve (bool): den Platz im Blatt freihalten
/// - fallback (content, none): Inhalt nur für das Blatt; ersetzt den freien Platz
/// - accent (auto, color): Farbe des Lösungseintrags, zugleich fett; `auto` = wie der Text
/// - ..deprecated (arguments): fängt alte Namen ab, nimmt nichts an
/// - body (content): Lösungsinhalt
/// -> content
#let lsg(reserve: true, fallback: none, accent: auto, ..deprecated, body) = {
  check-positional(package-name, "lsg", (none,) * 1 + deprecated.pos(), max: 1, hint: "nur der Lösungsinhalt steht ohne Namen")
  let given = deprecated.named()
  if reserve != true { given.insert("reserve", reserve) }
  if fallback != none { given.insert("fallback", fallback) }
  check-named(
    package-name,
    "lsg",
    given,
    renamed: (platz: "reserve", sonst: "fallback", farbe: "accent"),
    allowed: ("reserve", "fallback", "accent"),
  )
  check-type(package-name, "lsg", "reserve", reserve, bool)
  check-type(package-name, "lsg", "accent", accent, (auto, color), example: "red")
  let body = solution-text(accent, body)
  context {
    if has-solutions() { body } else if fallback != none { fallback } else if reserve {
      hide(body)
    }
  }
}

/// Eine Arbeitsfläche, die mit `workspaces: false` entfällt.
///
/// So setzt dieselbe Quelle das Blatt mit Schreibflächen und die
/// Lösungsfassung ohne sie.
///
/// ```typ
/// #workspace[#kariert(4)]
/// ```
///
/// - ..deprecated (arguments): fängt alte Namen ab, nimmt nichts an
/// - body (content): Inhalt der Arbeitsfläche, zum Beispiel `kariert(4)`
/// -> content
#let workspace(..deprecated, body) = {
  check-positional(package-name, "workspace", (none,) * 1 + deprecated.pos(), max: 1, hint: "nur der Inhalt der Arbeitsfläche steht ohne Namen")
  check-named(
    package-name,
    "workspace",
    deprecated,
    removed: (height: "war wirkungslos; die Höhe bestimmt der Inhalt, zum Beispiel `kariert(4)`"),
    allowed: (),
  )
  context {
    if aufgaben.internal.options-state.get().workspaces {
      body
    }
  }
}

/// Setzt mehrere Inhalte nebeneinander in Spalten.
///
/// ```typ
/// #minipage[Linke Spalte][Rechte Spalte]
///
/// #minipage(columns: (1fr, 2fr), gutter: 1cm)[
///   Schmale Spalte
/// ][
///   Breite Spalte
/// ]
/// ```
///
/// - columns (auto, int, array): Spalten wie bei `table`; `auto` gibt jedem Inhalt eine gleich breite Spalte
/// - align (alignment, array, function): Ausrichtung in den Zellen wie bei `table`
/// - gutter (length, relative, ratio, fraction): Abstand zwischen Spalten und zwischen Zeilen
/// - inset (length, relative, ratio, dictionary, array, function): Innenabstand der Zellen wie bei `table`
/// - ..cells (arguments): die Inhalte, je einer pro Zelle
/// -> content
#let minipage(columns: auto, align: horizon, gutter: 5mm, inset: 0pt, ..cells) = {
  let given = cells.named()
  if gutter != 5mm { given.insert("gutter", gutter) }
  check-named(
    package-name,
    "minipage",
    given,
    renamed: (spacing: "gutter"),
    removed: (
      row-gutter: "`gutter` gilt für Spalten und Zeilen",
      column-gutter: "`gutter` gilt für Spalten und Zeilen",
      stroke: "für ein eigenes Raster `grid` oder `table` schreiben",
      fill: "für ein eigenes Raster `grid` oder `table` schreiben",
      rows: "für ein eigenes Raster `grid` oder `table` schreiben",
    ),
    allowed: ("columns", "align", "gutter", "inset"),
  )
  check-type(package-name, "minipage", "columns", columns, (auto, int, array), example: "(1fr, 2fr)")
  check-type(package-name, "minipage", "align", align, (alignment, array, function), example: "top")
  if not is-relative(gutter) and type(gutter) != fraction {
    check-type(package-name, "minipage", "gutter", gutter, (relative, fraction), example: "5mm")
  }
  if not is-relative(inset) and type(inset) not in (dictionary, array, function) {
    check-type(package-name, "minipage", "inset", inset, (relative, dictionary, array, function), example: "5pt")
  }
  let bodies = cells.pos()
  table(
    stroke: none,
    columns: if columns == auto { (1fr,) * bodies.len() } else { columns },
    align: align,
    inset: inset,
    column-gutter: gutter,
    row-gutter: gutter,
    ..bodies,
  )
}

/// Ein Seitenumbruch, der nur in bestimmten Fassungen wirkt.
///
/// Ohne Bedingung ist es ein gewöhnlicher Umbruch. Mehrere Bedingungen müssen
/// alle zutreffen.
///
/// ```typ
/// #conditional-pagebreak(print: true)              // nur in der Druckfassung
/// #conditional-pagebreak(print: false)             // nur am Bildschirm
/// #conditional-pagebreak(solutions-visible: true)  // nur mit sichtbaren Lösungen
/// ```
///
/// - print (auto, bool): `true` = nur in der Druckfassung, `false` = nur in der Bildschirmfassung, `auto` =
///   in beiden
/// - solutions-visible (auto, bool): `true` = nur wenn Lösungen sichtbar sind, `false` = nur ohne Lösungen,
///   `auto` = in beiden Fällen
/// - weak (bool): schwacher Umbruch wie bei `pagebreak`
/// - to (str, none): `"even"` oder `"odd"` wie bei `pagebreak`
/// - ..deprecated (arguments): fängt alte Namen ab, nimmt nichts an
/// -> content
#let conditional-pagebreak(print: auto, solutions-visible: auto, weak: false, to: none, ..deprecated) = {
  check-positional(package-name, "conditional-pagebreak", deprecated)
  check-named(
    package-name,
    "conditional-pagebreak",
    deprecated,
    removed: (
      loesungen-only: "`solutions-visible: true` gilt für jede sichtbare Lösung; `loesungen-only` galt nur für die reine Lösungsfassung",
    ),
    allowed: ("print", "solutions-visible", "weak", "to"),
  )
  check-type(package-name, "conditional-pagebreak", "print", print, (auto, bool))
  check-type(package-name, "conditional-pagebreak", "solutions-visible", solutions-visible, (auto, bool))
  check-type(package-name, "conditional-pagebreak", "weak", weak, bool)
  check-value(package-name, "conditional-pagebreak", "to", to, (none, "even", "odd"))
  context {
    if print != auto and is-print() != print { return }
    if solutions-visible != auto and has-solutions() != solutions-visible { return }
    pagebreak(weak: weak, to: to)
  }
}

/// Setzt einen QR-Code.
///
/// Der Hintergrund ist durchsichtig, damit sich der Code in farbige Kästen
/// einfügt.
///
/// ```typ
/// #qr-code("https://typst.app", width: 2cm)
/// ```
///
/// - url (str): Adresse oder Text des Codes
/// - width (auto, length): Breite
/// - quiet-zone (bool, int): weißer Rand um den Code; `true` = vier Felder, eine Zahl = so viele Felder
/// - fill (color, gradient): Farbe der dunklen Felder
/// - background-fill (color, gradient, none): Farbe hinter dem Code; `none` = durchsichtig
/// - ..deprecated (arguments): fängt alte Namen ab, nimmt nichts an
/// -> content
#let qr-code(url, width: auto, quiet-zone: false, fill: black, background-fill: none, ..deprecated) = {
  check-positional(package-name, "qr-code", (none,) * 1 + deprecated.pos(), max: 1, hint: "nur die Adresse steht ohne Namen")
  let given = deprecated.named()
  if fill != black { given.insert("fill", fill) }
  if background-fill != none { given.insert("background-fill", background-fill) }
  check-named(
    package-name,
    "qr-code",
    given,
    renamed: (light-color: "background-fill", background: "background-fill", dark-color: "fill"),
    removed: (
      alt: "war wirkungslos",
      options: "`qrcode` aus `@preview/zebra:0.1.0` selbst importieren",
      height: "`qrcode` aus `@preview/zebra:0.1.0` selbst importieren",
      module-size: "`qrcode` aus `@preview/zebra:0.1.0` selbst importieren",
    ),
    allowed: ("width", "quiet-zone", "fill", "background-fill"),
  )
  check-type(package-name, "qr-code", "url", url, (str, bytes), example: "\"https://typst.app\"")
  check-type(package-name, "qr-code", "width", width, (auto, length), example: "2cm")
  check-type(package-name, "qr-code", "quiet-zone", quiet-zone, (bool, int))
  check-type(package-name, "qr-code", "fill", fill, (color, gradient), example: "black")
  check-type(package-name, "qr-code", "background-fill", background-fill, (color, gradient, none), example: "white")
  zebra-qrcode(
    url,
    ..if width != auto { (width: width) },
    // zebra setzt ohne Angabe keinen Rand
    ..if quiet-zone != false { (quiet-zone: quiet-zone) },
    fill: fill,
    background-fill: if background-fill == none { white.transparentize(100%) } else { background-fill },
  )
}

/// Ein Link mit Symbol davor.
///
/// ```typ
/// #icon-link("https://typst.app")[Zur Typst-App]
/// #icon-link("https://github.com", icon: emoji.cat, fill: black)[GitHub]
/// ```
///
/// - url (str, label, location, dictionary): Zieladresse oder Sprungziel im Dokument – alles, was `link` annimmt
/// - icon (auto, content, str, symbol): Symbol vor dem Text; `auto` = Kettenglied
/// - fill (color): Farbe des Linktexts
/// - ..deprecated (arguments): fängt alte Namen ab, nimmt nichts an
/// - body (content, str): Linktext
/// -> content
#let icon-link(url, icon: auto, fill: blue, ..deprecated, body) = {
  check-positional(package-name, "icon-link", (none,) * 2 + deprecated.pos(), max: 2, hint: "nur Adresse und Linktext stehen ohne Namen")
  let given = deprecated.named()
  if fill != blue { given.insert("fill", fill) }
  check-named(package-name, "icon-link", given, renamed: (color: "fill"), allowed: ("icon", "fill"))
  check-type(package-name, "icon-link", "url", url, (str, label, location, dictionary), example: "\"https://typst.app\"")
  check-type(package-name, "icon-link", "icon", icon, (auto, content, str, symbol), example: "emoji.chain")
  check-type(package-name, "icon-link", "fill", fill, color, example: "blue")
  let shown = if icon == auto { emoji.chain } else { icon }
  link(url)[#shown #text(fill: fill, [#body])]
}

/// Ein Zettel mit QR-Code und Link darunter.
///
/// Die Schrift des Links passt sich der Breite an.
///
/// ```typ
/// #qr-box("https://typst.app", width: 3cm)[Typst-App]
/// ```
///
/// - url (str): Adresse für QR-Code und Link
/// - width (length): Breite des Zettels
/// - rotation (auto, angle): Drehung des Zettels; `auto` = ungedreht
/// - ..deprecated (arguments): fängt alte Namen ab, nimmt nichts an
/// - body (content, str): Linktext unter dem Code
/// -> content
#let qr-box(url, width: 3cm, rotation: auto, ..deprecated, body) = {
  check-positional(package-name, "qr-box", (none,) * 2 + deprecated.pos(), max: 2, hint: "nur Adresse und Linktext stehen ohne Namen")
  check-named(
    package-name,
    "qr-box",
    deprecated,
    removed: (
      fill: "`stickybox` direkt benutzen",
      tape: "`stickybox` direkt benutzen",
    ),
    allowed: ("width", "rotation"),
  )
  check-type(package-name, "qr-box", "url", url, str, example: "\"https://typst.app\"")
  check-type(package-name, "qr-box", "width", width, length, example: "3cm")
  check-type(package-name, "qr-box", "rotation", rotation, (auto, angle), example: "5deg")
  stickybox(width: width, ..if rotation != auto { (rotation: rotation) })[
    #set std.align(center)
    #qr-code(url, width: 0.75 * width)
    #std.align(
      center,
      layout(available => {
        // Zielbreite: 80 % des Zettels, höchstens aber der Platz innerhalb
        // seines Innenabstands – sonst trennte der Linktext („App-let").
        let target-width = calc.min(0.8 * width, available.width)
        let with-icon(size) = text(size, hyphenate: false, icon-link(url, body))
        let without-icon(size) = text(size, blue, hyphenate: false, link(url, body))
        let text-size = 12pt
        let shown = with-icon(text-size)
        let has-icon = true
        while measure(with-icon(text-size)).width > target-width and text-size > 10pt {
          text-size = text-size - 0.1pt
          shown = with-icon(text-size)
        }
        if text-size <= 10pt {
          has-icon = false
          while measure(without-icon(text-size)).width < target-width and text-size < 12pt {
            text-size = text-size + 0.1pt
          }
          // Passt der Text auch ohne Symbol nicht, bis 8 pt verkleinern; danach
          // bricht er an Leerzeichen oder Bindestrich um, getrennt wird nicht.
          while measure(without-icon(text-size)).width > target-width and text-size > 8pt {
            text-size = text-size - 0.1pt
          }
          shown = without-icon(text-size)
        }
        text(
          size: text-size,
          [
            #v(-1em)
            #v(0.05 * width)
            #shown
            #if has-icon { v(0.05 * width) }
          ],
        )
      }),
    )
  ]
}

// Hinweis für Argumente, die an unify gingen.
#let unify-hint = "`unify` selbst importieren: `#import \"@preview/unify:0.8.1\" as unify`"
#let unify-removed = (
  thousandsep: unify-hint,
  multiplier: unify-hint,
  space: unify-hint,
  rawunit: unify-hint,
  num-unit-space: unify-hint,
  e: unify-hint,
  per-mode: unify-hint,
  digits: unify-hint,
)

/// Setzt eine Größe aus Zahl und Einheit.
///
/// Zahl und Einheit dürfen Text oder Inhalt sein. Was keine bekannte Einheit
/// ist, steht als Text hinter der Zahl (`Stück`, `Uhr`).
///
/// ```typ
/// #qty[9.81][m/s^2]
/// #qty("230", "V")
/// #qty("24", "Stück")
/// ```
///
/// - value (str, int, float, content): Zahlenwert
/// - units (str, content): Einheit, zum Beispiel `"m/s^2"`
/// - per (str): Bruch in der Einheit: `"fraction"` (Bruchstrich), `"symbol"` (Schrägstrich) oder
///   `"power"` (negativer Exponent)
/// - ..deprecated (arguments): fängt Argumente ab, die früher an unify gingen; nimmt nichts an
/// -> content
#let qty(value, units, per: "fraction", ..deprecated) = {
  check-positional(package-name, "qty", (none,) * 2 + deprecated.pos(), max: 2, hint: "nur Zahl und Einheit stehen ohne Namen")
  check-named(package-name, "qty", deprecated, removed: unify-removed, allowed: ("per",))
  check-type(package-name, "qty", "value", value, (str, int, float, content), example: "\"9.81\"")
  check-type(package-name, "qty", "units", units, (str, content), example: "\"m/s^2\"")
  check-value(package-name, "qty", "per", per, unit-fractions.keys())
  let per = unit-fractions.at(per)
  let units = normalize-unit(to-unit-text(units))
  context {
    let code = unknown-unit-code(units, per, " #h(0.166667em) ")
    if code == none { unify-qty(to-unit-text(value), units, per: per) } else {
      unify-qty(to-unit-text(value), code, rawunit: true, space: "")
    }
  }
}

/// Setzt eine Zahl mit Dezimalkomma. Ab sechs Stellen vor dem Komma und ab
/// fünf dahinter trennt ein schmaler Abstand Dreiergruppen.
///
/// ```typ
/// #num[3.14]
/// #num("1234567.8")
/// ```
///
/// - value (str, int, float, content): Zahl
/// - ..deprecated (arguments): fängt Argumente ab, die früher an unify gingen; nimmt nichts an
/// -> content
#let num(value, ..deprecated) = {
  check-positional(package-name, "num", (none,) * 1 + deprecated.pos(), max: 1, hint: "nur die Zahl steht ohne Namen")
  check-named(package-name, "num", deprecated, removed: unify-removed, allowed: ())
  check-type(package-name, "num", "value", value, (str, int, float, content), example: "\"3.14\"")
  unify-num(to-unit-text(value))
}

/// Setzt eine Einheit ohne Zahl.
///
/// ```typ
/// #unit[N/m^2]
/// #unit("km/h")
/// ```
///
/// - units (str, content): Einheit, zum Beispiel `"N/m^2"`
/// - per (str): Bruch in der Einheit: `"fraction"` (Bruchstrich), `"symbol"` (Schrägstrich) oder
///   `"power"` (negativer Exponent)
/// - ..deprecated (arguments): fängt Argumente ab, die früher an unify gingen; nimmt nichts an
/// -> content
#let unit(units, per: "fraction", ..deprecated) = {
  check-positional(package-name, "unit", (none,) * 1 + deprecated.pos(), max: 1, hint: "nur die Einheit steht ohne Namen")
  check-named(package-name, "unit", deprecated, removed: unify-removed, allowed: ("per",))
  check-type(package-name, "unit", "units", units, (str, content), example: "\"N/m^2\"")
  check-value(package-name, "unit", "per", per, unit-fractions.keys())
  let per = unit-fractions.at(per)
  let units = normalize-unit(to-unit-text(units))
  context {
    let code = unknown-unit-code(units, per, "")
    if code == none { unify-unit(units, per: per) } else { eval("$" + code + "$") }
  }
}

/// Zeichenfläche von cetz mit den Achsen der Schule-Pakete: Teilstriche nach
/// innen, graues Gitter, Pfeilspitzen, Achsenbeschriftung an den Enden.
///
/// ```typ
/// #canvas(length: 0.8cm, {
///   draw.line((0, 0), (3, 2))
///   draw.circle((3, 2), radius: 0.2)
/// })
/// ```
///
/// - length (length): Länge einer Einheit
/// - padding (none, int, float, length, array, dictionary): Rand um die Zeichnung wie bei `cetz.canvas`
/// - ..deprecated (arguments): fängt weitere cetz-Argumente ab, nimmt nichts an
/// - body (array): Zeichenbefehle aus `draw`
/// -> content
#let canvas(length: 1cm, padding: none, ..deprecated, body) = {
  let cetz-hint = "`cetz.canvas` nach `#import \"@preview/cetz:0.4.2\"` benutzen"
  check-positional(package-name, "canvas", (none,) * 1 + deprecated.pos(), max: 1, hint: "nur die Zeichenbefehle stehen ohne Namen")
  check-named(
    package-name,
    "canvas",
    deprecated,
    removed: (baseline: cetz-hint, debug: cetz-hint, background: cetz-hint, stroke: cetz-hint),
    allowed: ("length", "padding"),
  )
  check-type(package-name, "canvas", "length", length, std.length, example: "1cm")
  cetz-canvas(
    length: length,
    padding: padding,
    {
      draw.set-style(
        axes: (
          tick: (offset: -50%, minor-offset: -25%, minor-length: 100%),
          grid: (
            stroke: (paint: rgb("#AAAAAA").lighten(10%), dash: "solid", thickness: 0.5pt),
            fill: none,
          ),
          minor-grid: (
            stroke: (paint: rgb("#AAAAAA").lighten(10%), dash: "solid", thickness: 0.5pt),
            fill: none,
          ),
          mark: (end: "straight"),
          x: (label: (anchor: "south-east", offset: -0.2)),
          y: (label: (anchor: "north-west", offset: -0.2)),
          overshoot: 8pt,
        ),
      )
      body
    },
  )
}

// Zahl der Rasterplätze einer Zelle: `table.cell(colspan: 2, rowspan: 3)`
// belegt sechs, Linien (`table.hline`, `table.vline`) keinen.
#let cell-span(cell) = {
  if type(cell) != content { return 1 }
  if cell.func() == table.cell { return cell.at("colspan", default: 1) * cell.at("rowspan", default: 1) }
  if cell.func() in (table.hline, table.vline) { return 0 }
  1
}

// Breite einer Zelle in Spalten (für die Spaltenzahl aus `header`).
#let cell-width(cell) = {
  if type(cell) == content and cell.func() == table.cell { return cell.at("colspan", default: 1) }
  if type(cell) == content and cell.func() in (table.hline, table.vline) { return 0 }
  1
}

// Wendet `wrap` auf den Inhalt einer Zelle an; eine `table.cell` behält ihre
// Einstellungen (colspan, fill …), Linien bleiben unverändert.
#let map-cell(cell, wrap) = {
  if type(cell) == content and cell.func() == table.cell {
    let fields = cell.fields()
    let body = fields.remove("body")
    table.cell(..fields, wrap(body))
  } else if type(cell) == content and cell.func() in (table.hline, table.vline) {
    cell
  } else {
    wrap(cell)
  }
}

// Zahlen und Text werden zu Inhalt. Eine leere Zelle (`none`, `[]`) bekommt
// unsichtbar die Höhe einer Textzeile, damit eine leere Zeile nicht zusammenfällt.
#let empty-cell = hide[0]
#let to-cell(value) = {
  if value == none or value == [] { empty-cell } else if type(value) in (int, float, decimal) { [#value] } else if (
    type(value) == str
  ) { [#value] } else { value }
}

// Oberer und unterer Innenabstand aus `inset` (Länge oder Dictionary wie bei `table`).
#let vertical-inset(inset) = {
  if type(inset) != dictionary { return (inset, inset) }
  let rest = inset.at("rest", default: 0pt)
  let y = inset.at("y", default: rest)
  (inset.at("top", default: y), inset.at("bottom", default: y))
}

/// Eine Tabelle zum Ausfüllen: Kopfzeile, leere oder vorgegebene Zellen und
/// Lösungen in den Zellen.
///
/// Die Kopfzeile steht in `header`; daraus ergibt sich die Spaltenzahl. Die
/// Zellen folgen zeilenweise wie bei `table`; eine Zeile darf auch als Liste
/// stehen. Fehlende Zellen bleiben leer, `rows` legt die Zahl der Zeilen unter
/// dem Kopf fest. `row-height` ist eine Mindesthöhe: Eine Zeile wächst mit
/// ihrem Inhalt, eine längere Lösung läuft also nicht über. So genügt eine
/// Tabelle für Blatt und Lösung: `lsg[…]` in den Zellen.
///
/// ```typ
/// #tabelle(header: ([Stoff], [Dichte in g/cm³]), rows: 3, row-height: 1cm,
///   [Wasser], lsg[1,0],
///   [Eisen], lsg[7,9],
/// )
/// #tabelle(
///   columns: (auto, 1fr, 1fr), header-column: true, striped: true,
///   title: [Messreihe 1],
///   [$t$ in s], [0], [5],
///   [$s$ in m], lsg[0], lsg[12],
/// )
/// ```
///
/// - header (none, array): Inhalte der Kopfzeile; fett und grau hinterlegt, wiederholt sich nach einem Seitenumbruch
/// - columns (auto, int, array): Spalten wie bei `table`; `auto` = so viele gleich breite Spalten, wie `header` Zellen hat
/// - rows (auto, int): Zahl der Zeilen unter dem Kopf; fehlende Zellen bleiben leer. `auto` = so viele, wie die Zellen füllen
/// - row-height (auto, length): Mindesthöhe jeder Zeile einschließlich der Kopfzeile; `auto` = so hoch wie der Inhalt
/// - title (none, content, str): Leiste über allen Spalten, etwa der Name einer Tabelle oder Messreihe
/// - header-column (bool): die erste Spalte wie die Kopfzeile setzen (fett, grau)
/// - striped (bool): jede zweite Zeile unter dem Kopf hellgrau hinterlegen
/// - align (alignment, array, function): Ausrichtung in den Zellen wie bei `table`
/// - font-size (auto, length): Schriftgröße in der Tabelle; `auto` = wie der umgebende Text
/// - inset (length, dictionary): Innenabstand der Zellen wie bei `table`
/// - stroke (auto, none, length, color, stroke, dictionary, function): Linien wie bei `table`; `auto` = die
///   Linien des Themes, ohne Theme feine graue Linien
/// - fill (auto, none, color, array, function): Hintergrund wie bei `table`; `auto` = Titel, Kopf und
///   Kopfspalte grau, mit `striped` Streifen
/// - breakable (bool): die Tabelle darf über einen Seitenumbruch laufen
/// - ..cells (arguments): die Zellen, zeilenweise; eine Zeile darf als Liste stehen
/// -> content
#let tabelle(
  header: none,
  columns: auto,
  rows: auto,
  row-height: auto,
  title: none,
  header-column: false,
  striped: false,
  align: left + horizon,
  font-size: auto,
  inset: (x: 0.5em, y: 0.4em),
  stroke: auto,
  fill: auto,
  breakable: true,
  ..cells,
) = {
  let function = "tabelle"
  check-named(
    package-name,
    function,
    cells,
    renamed: (
      kopf: "header",
      kopfzeile: "header",
      spalten: "columns",
      zeilen: "rows",
      leer: "rows",
      empty-rows: "rows",
      hoehe: "row-height",
      zeilenhoehe: "row-height",
      min-height: "row-height",
      titel: "title",
      kopfspalte: "header-column",
      zebra: "striped",
      ausrichtung: "align",
      groesse: "font-size",
      size: "font-size",
    ),
    allowed: (
      "header", "columns", "rows", "row-height", "title", "header-column", "striped", "align", "font-size", "inset",
      "stroke", "fill", "breakable",
    ),
  )
  check-type(package-name, function, "header", header, (none, array), example: "([Name], [Wert])")
  check-type(package-name, function, "columns", columns, (auto, int, array), example: "(auto, 1fr, 1fr)")
  check-type(package-name, function, "rows", rows, (auto, int), example: "4")
  check-type(package-name, function, "row-height", row-height, (auto, length), example: "1cm")
  check-type(package-name, function, "title", title, (none, content, str), example: "[Messreihe 1]")
  check-type(package-name, function, "header-column", header-column, bool)
  check-type(package-name, function, "striped", striped, bool)
  check-type(package-name, function, "align", align, (alignment, array, std.function), example: "left + horizon")
  check-type(package-name, function, "font-size", font-size, (auto, length), example: "10pt")
  check-type(package-name, function, "inset", inset, (length, dictionary), example: "(x: 0.5em, y: 0.4em)")
  check-type(
    package-name,
    function,
    "stroke",
    stroke,
    (auto, none, length, color, gradient, std.stroke, dictionary, std.function),
    example: "0.5pt + gray",
  )
  check-type(package-name, function, "fill", fill, (auto, none, color, gradient, array, std.function), example: "luma(240)")
  check-type(package-name, function, "breakable", breakable, bool)
  if type(rows) == int and rows < 0 { fail(function, "`rows` muss 0 oder größer sein") }
  if title == "" { fail(function, "`title: \"\"` – für „kein Titel\" `none` schreiben oder weglassen") }

  let header-cells = if header == none { () } else { header.map(to-cell) }
  // Spaltenzahl
  let count = if columns == auto {
    if header == none {
      fail(function,
        "ohne `header` braucht die Tabelle `columns` – zum Beispiel `columns: 3` oder `columns: (auto, 1fr, 1fr)`",
      )
    }
    header-cells.map(cell-width).sum(default: 0)
  } else if type(columns) == int { columns } else { columns.len() }
  if count < 1 { fail(function, "die Tabelle braucht mindestens eine Spalte") }
  let column-sizes = if columns == auto { (1fr,) * count } else { columns }

  // Zellen: eine Liste ist eine Zeile
  let body-cells = cells.pos().map(cell => if type(cell) == array { cell } else { (cell,) }).flatten().map(to-cell)
  let used = body-cells.map(cell-span).sum(default: 0)
  let body-rows = calc.ceil(used / count)
  if rows != auto {
    if used > rows * count {
      fail(function,
        "`rows: " + str(rows) + "` fasst " + str(rows * count) + " Zellen, es stehen aber " + str(used)
          + " da – `rows` erhöhen oder weglassen",
      )
    }
    body-rows = rows
  }
  body-cells += (empty-cell,) * (body-rows * count - used)

  let header-rows = calc.ceil(header-cells.map(cell-span).sum(default: 0) / count)
  let title-rows = if title == none { 0 } else { 1 }
  let first-body-row = title-rows + header-rows

  // Mindesthöhe: eine unsichtbare Strebe neben dem Inhalt jeder Zelle
  let (inset-top, inset-bottom) = vertical-inset(inset)
  let vertical(x, y, cell) = {
    let a = if type(cell) == content and cell.func() == table.cell and cell.has("align") { cell.align } else if (
      type(align) == array
    ) { align.at(calc.rem(x, align.len())) } else if type(align) == std.function { align(x, y) } else { align }
    if type(a) == alignment and a.y != none { a.y } else { top }
  }
  let strut(x, y, cell) = {
    if row-height == auto { return cell }
    map-cell(cell, body => grid(
      columns: (0pt, auto),
      align: vertical(x, y, cell),
      box(height: row-height - inset-top - inset-bottom), body,
    ))
  }
  // Setzt Zellen ab Zeile `start` und vergibt Spalte und Zeile für Ausrichtung und Kopfspalte.
  let place-cells(list, start, emphasize) = {
    let (x, y) = (0, start)
    let placed = ()
    for cell in list {
      let span = cell-width(cell)
      let styled = if emphasize or (header-column and x == 0 and span > 0) { map-cell(cell, strong) } else { cell }
      placed.push(if span > 0 { strut(x, y, styled) } else { styled })
      x += span
      if x >= count { x = 0; y += 1 }
    }
    placed
  }

  let title-fill = luma(228)
  let header-fill = luma(240)
  let stripe-fill = luma(245)
  let default-fill = (x, y) => {
    if y < title-rows { title-fill } else if y < first-body-row { header-fill } else if header-column and x == 0 {
      header-fill
    } else if striped and calc.odd(y - first-body-row) { stripe-fill }
  }

  let head = ()
  if title != none {
    head.push(table.cell(colspan: count, std.align(left + horizon, strong(to-cell(title)))))
  }
  head += place-cells(header-cells, title-rows, true)

  let body = place-cells(body-cells, first-body-row, false)
  let result = context {
    let themed = aufgaben.internal.theme-state.get() != none
    let line = if stroke != auto { stroke } else if themed { none } else { 0.5pt + luma(150) }
    set text(size: font-size) if font-size != auto
    set par(justify: false)
    table(
      columns: column-sizes,
      align: align,
      inset: inset,
      fill: if fill == auto { default-fill } else { fill },
      // Mit Theme und `stroke: auto` gelten die Linien aus `set table` des Themes.
      ..if not (stroke == auto and themed) { (stroke: line) },
      ..if head.len() > 0 { (table.header(..head),) },
      ..body,
    )
  }
  if breakable { result } else { block(breakable: false, result) }
}

// Ankreuzkästchen; `checked` setzt das Kreuz. Gleiche Größe mit und ohne Kreuz,
// damit sich Blatt und Lösung nicht verschieben.
#let cross-box(checked, ink: black) = box(
  width: 0.85em,
  height: 0.85em,
  baseline: 0.1em,
  stroke: 0.6pt + luma(70),
  if checked {
    let ink = 1.1pt + ink
    place(std.line(start: (18%, 18%), end: (82%, 82%), stroke: ink))
    place(std.line(start: (18%, 82%), end: (82%, 18%), stroke: ink))
  },
)

/// Ein einzelnes Kästchen zum Ankreuzen, für Auswahlen im Satz oder in einer
/// eigenen Anordnung. Das Kreuz steht nur in der Lösung; für eine Liste aus
/// Aussagen gibt es `ankreuztabelle`.
///
/// ```typ
/// Kupfer ist ein #ankreuzfeld(true) Leiter #ankreuzfeld(false) Isolator.
/// ```
///
/// - answer (bool): gehört hier ein Kreuz hin?
/// - accent (auto, color): Farbe des Kreuzes; `auto` = Schwarz
/// - ..deprecated (arguments): fängt alte Namen ab, nimmt nichts an
/// -> content
#let ankreuzfeld(answer, accent: auto, ..deprecated) = {
  check-positional(
    package-name,
    "ankreuzfeld",
    (none,) + deprecated.pos(),
    max: 1,
    hint: "nur die Antwort steht ohne Namen: `ankreuzfeld(true)`",
  )
  check-named(
    package-name,
    "ankreuzfeld",
    deprecated,
    renamed: (farbe: "accent"),
    allowed: ("accent",),
  )
  check-type(package-name, "ankreuzfeld", "answer", answer, bool)
  check-type(package-name, "ankreuzfeld", "accent", accent, (auto, color), example: "red")
  context cross-box(has-solutions() and answer, ink: if accent == auto { black } else { accent })
}

/// Eine Tabelle zum Ankreuzen: links die Aussagen, rechts je Wahlmöglichkeit
/// ein Kästchen. Das Kreuz steht nur in der Lösung.
///
/// Jede Zeile ist eine Liste aus Aussage und richtiger Antwort. Die Antwort ist
/// eine der Wahlmöglichkeiten aus `choices`, bei zwei Wahlmöglichkeiten auch
/// `true` (die erste) oder `false` (die zweite), eine Liste für mehrere
/// Kreuze oder `none` für kein Kreuz (etwa eine Vermutung).
///
/// ```typ
/// #ankreuztabelle(number: true,
///   ([Strom fließt nur im geschlossenen Stromkreis.], true),
///   ([Eine Batterie erzeugt Elektronen.], false),
/// )
/// #ankreuztabelle(choices: ([Leiter], [Isolator]),
///   ([Kupfer], [Leiter]),
///   ([Glas], [Isolator]),
/// )
/// ```
///
/// - choices (array): die Wahlmöglichkeiten, je eine Spalte mit Kästchen
/// - header (auto, none, array): Kopfzeile; `auto` = „Aussage“ und die Wahlmöglichkeiten, `none` = keine
/// - number (bool): die Aussagen nummerieren
/// - columns (auto, array): Spalten wie bei `table`; `auto` = Aussage breit, Kästchenspalten so schmal wie ihr Kopf
/// - row-height (auto, length): Mindesthöhe jeder Zeile
/// - striped (bool): jede zweite Zeile hellgrau hinterlegen
/// - font-size (auto, length): Schriftgröße in der Tabelle
/// - breakable (bool): die Tabelle darf über einen Seitenumbruch laufen
/// - ..items (arguments): die Zeilen, je `(Aussage, Antwort)`
/// -> content
#let ankreuztabelle(
  choices: ([richtig], [falsch]),
  header: auto,
  number: false,
  columns: auto,
  row-height: auto,
  striped: false,
  font-size: auto,
  breakable: true,
  ..items,
) = {
  let function = "ankreuztabelle"
  check-named(
    package-name,
    function,
    items,
    renamed: (
      optionen: "choices",
      auswahl: "choices",
      options: "choices",
      kopf: "header",
      koepfe: "choices",
      nummer: "number",
      nummeriert: "number",
      numbered: "number",
      spalten: "columns",
      hoehe: "row-height",
      zeilenhoehe: "row-height",
      groesse: "font-size",
      size: "font-size",
      zebra: "striped",
    ),
    allowed: ("choices", "header", "number", "columns", "row-height", "striped", "font-size", "breakable"),
  )
  check-type(package-name, function, "choices", choices, array, example: "([richtig], [falsch])")
  check-type(package-name, function, "header", header, (auto, none, array), example: "([Aussage], [stimmt], [stimmt nicht])")
  check-type(package-name, function, "number", number, bool)
  check-type(package-name, function, "columns", columns, (auto, array), example: "(1fr, 2cm, 2cm)")
  check-type(package-name, function, "row-height", row-height, (auto, length), example: "0.8cm")
  check-type(package-name, function, "striped", striped, bool)
  check-type(package-name, function, "font-size", font-size, (auto, length), example: "10pt")
  check-type(package-name, function, "breakable", breakable, bool)
  if choices.len() == 0 { fail(function, "`choices` braucht mindestens eine Wahlmöglichkeit") }

  let options = choices.map(to-cell)
  let count = options.len() + if number { 2 } else { 1 }
  let head = if header == auto {
    (..if number { ([],) }, [Aussage], ..options)
  } else { header }
  if head != none and head.map(cell-width).sum(default: 0) != count {
    fail(
      function,
      "`header` hat " + str(head.map(cell-width).sum(default: 0)) + " Zellen, die Tabelle aber " + str(count)
        + " Spalten" + if number { " (mit Nummer)" } else { "" },
    )
  }
  if columns != auto and columns.len() != count {
    fail(function, "`columns` nennt " + str(columns.len()) + " Spalten, die Tabelle hat " + str(count))
  }

  // Antwort einer Zeile -> Liste der Spalten (Index in `options`), die ein Kreuz bekommen
  let marked(index, answer) = {
    let where = "Zeile " + str(index + 1) + ": "
    if answer == none { return () }
    if type(answer) == bool {
      if options.len() != 2 {
        fail(
          function,
          where + "`true`/`false` geht nur bei zwei Wahlmöglichkeiten – die Antwort als eine der `choices` angeben",
        )
      }
      return if answer { (0,) } else { (1,) }
    }
    let answers = if type(answer) == array { answer } else { (answer,) }
    answers.map(given => {
      let found = options.position(option => option == to-cell(given))
      if found == none {
        fail(
          function,
          where + "die Antwort " + repr(given) + " ist keine der Wahlmöglichkeiten – erlaubt: "
            + choices.map(repr).join(", "),
        )
      }
      found
    })
  }

  let cells = ()
  for (index, row) in items.pos().enumerate() {
    if type(row) != array or row.len() != 2 {
      fail(
        function,
        "Zeile " + str(index + 1) + ": eine Zeile ist `(Aussage, Antwort)`, zum Beispiel `([Kupfer leitet.], true)`",
      )
    }
    let (statement, answer) = row
    let hits = marked(index, answer)
    if number { cells.push([#(index + 1)]) }
    cells.push(statement)
    for column in range(options.len()) {
      cells.push(context cross-box(has-solutions() and column in hits))
    }
  }

  let centered = center + horizon
  tabelle(
    header: head,
    columns: if columns == auto { (..if number { (auto,) }, 1fr, ..(auto,) * options.len()) } else { columns },
    align: (..if number { (centered,) }, left + horizon, ..(centered,) * options.len()),
    row-height: row-height,
    striped: striped,
    font-size: font-size,
    breakable: breakable,
    ..cells,
  )
}
