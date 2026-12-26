#import "@schule/aufgaben:0.3.1": *
#import "@schule/random:0.0.1": *
#import "@schule/insert-a-word:0.0.3": *
#import "@schule/energy-sketch:0.0.2": *
#import "@schule/patterns:0.0.2": *
#import "@preview/eqalc:0.1.3": *
#import "@preview/zero:0.5.0": *
#import "@schule/mathematik:0.0.2": geogebra-algebra, geogebra-cell, graphen, kreisdiagramm, steckbrief
#import "@schule/informatik:0.0.2": *
#import "@schule/physik:0.0.2": (
  // Tabellen und Daten
  berechnung,
  datensatz,
  messdaten,
  messwerttabelle,
  pk,
  // Regression
  lineare_regression,
  quadratische_regression,
  wurzel_regression,
  exponentielle_regression,
  polynom_regression,
  potenz_regression,
  // Schaltkreis-Basis
  schaltkreis,
  zap,
  // Komponenten
  source,
  simple-source,
  multimeter,
  lamp,
  amperemeter,
  voltmeter,
  motor,
  generator,
)
#import "@schule/operatoren:0.0.1": operator, operatoren-liste
#import "@preview/fontawesome:0.6.0": *
#import "@preview/zebra:0.1.0": qrcode as qr-code-zebra
#import "@preview/cetz:0.4.2": *
#import "@preview/cetz-plot:0.1.3": *
#import "@preview/codly:1.3.0": *
#import "@preview/colorful-boxes:1.4.3": *
#import "@preview/gentle-clues:1.2.0" as _gc
#import "themes.typ": themes, _theme-aufloesen
#import "@preview/unify:0.8.1": (
  _format-unit-from-lists as unify-format, _postfixes as unify-postfixes, _prefixes as unify-prefixes,
  _replace-unicode-exponents as unify-exponents, _units as unify-units,
)
#import "@preview/unify:0.8.1": add-unit, num as unify-num, qty as unify-qty, unit as unify-unit

// Teilaufgabe: bleibt zusammen, solange sie auf eine Seite passt, sonst bricht sie um.
#let _teilaufgabe-umbruch(inhalt) = layout(platz => {
  let hoch = platz.height.pt() != float.inf and measure(block(width: platz.width, inhalt)).height > platz.height
  block(width: 100%, breakable: hoch, inhalt)
})

// Titel ohne Aufzählung: `[2. Klassenarbeit]` ist für Typst eine Aufzählung mit
// einem Eintrag; im Titel ist die Zahl Text. Alles andere bleibt unverändert.
#let _titel-inline(titel) = {
  if type(titel) != content { return titel }
  let teile = if titel.has("children") { titel.children } else { (titel,) }
  let mit-zahl(teil) = teil.func() == enum.item and type(teil.at("number", default: auto)) == int
  if teile.filter(teil => teil.func() == enum.item).len() != 1 or not teile.any(mit-zahl) { return titel }
  teile.map(teil => if mit-zahl(teil) { [#str(teil.number). #teil.body] } else { teil }).join()
}

// Klartext eines Inhalts: [ A] -> " A", [$Omega$] -> "Ω". repr() lieferte für
// solche Inhalte Strukturtext, den unify nicht kennt - die Einheit fehlte dann still.
#let _klartext(value) = {
  if type(value) == str { return value }
  if type(value) != content { return str(value) }
  if value.has("text") { return value.text }
  if value.has("children") { return value.children.map(_klartext).join(default: "") }
  if value.has("body") { return _klartext(value.body) }
  if value.func() == [ ].func() { return " " }
  none
}


#let _to-unify-str(value) = {
  if type(value) in (str, int, float) {
    str(value)
  } else if type(value) == content and _klartext(value) != none {
    _klartext(value).trim()
  } else if type(value) == content {
    let rendered = repr(value)
    if rendered.starts-with("[") and rendered.ends-with("]") and rendered.len() >= 2 {
      rendered.slice(1, rendered.len() - 1)
    } else {
      rendered
    }
  } else {
    repr(value)
  }
}

// Schreibweisen, die unify ohne Meldung weglässt, auf seine Namen abbilden.
#let _unify-einheit(s) = {
  s.trim().replace("°C", "dC").replace("Ω", "Ohm").replace("µ", "u").replace("μ", "u").replace("€", "eur")
    .replace(regex("/ *\\(([^()]*)\\)"), treffer => "/" + treffer.captures.first().trim().split(regex(" *[*·⋅] *| +")).join("/"))
    .replace(regex(" *[*·⋅] *"), " ")
}

/// Formelcode einer Einheit, in der ein Teil unify nicht bekannt ist (`Stück`,
/// `Uhr`, `ct/kWh`), sonst `none`. unify ließe solche Teile ohne Meldung weg;
/// hier stehen sie als Text (braucht `context`).
///
/// - value (str): Einheit, schon mit `_unify-einheit` umgeschrieben
/// - per (str): Bruch wie bei unify
/// - space (str): Abstand vor der Einheit, als Formelcode
/// -> str, none
#let _unbekannte-einheit(value, per, space) = {
  let (words, symbols, _, symbol-spaces) = unify-units()
  let (prefix-words, prefixes) = unify-prefixes()
  let is-word(part) = part in words or part in prefix-words or part in unify-postfixes or part == "per"
  if lower(value).split(" ").all(part => part == "" or is-word(part)) { return none }
  // Zeichen einer Kurzschreibweise (`km`, `kWh`) oder `none`
  let lookup(part) = {
    if part in symbols { return (code: symbols.at(part), space: symbol-spaces.at(part)) }
    let letters = part.clusters()
    for count in range(1, letters.len()) {
      let (prefix, rest) = (letters.slice(0, count).join(), letters.slice(count).join())
      if prefix in prefixes and rest in symbols {
        return (code: prefixes.at(prefix) + symbols.at(rest), space: symbol-spaces.at(rest))
      }
    }
    none
  }
  let as-text(part) = "\"" + part.replace("\\", "\\\\").replace("\"", "\\\"") + "\""
  let (numerator, denominator, found-unknown) = ((), (), false)
  for chunk in unify-exponents(value).replace(regex(" */ *"), "/").split(regex(" +")) {
    for (index, part) in chunk.split("/").enumerate() {
      let (name, ..exponent) = part.split("^")
      let known = lookup(name)
      let exponent = exponent.at(0, default: none)
      if known == none { found-unknown = true }
      if index > 0 {
        denominator.push((symbol: if known == none { as-text(name) } else { known.code }, exponent: exponent, space: true))
      } else if known == none and exponent == none and numerator.len() > 0 and numerator.last().at("text", default: none) != none {
        // Mehrere Wörter bleiben ein Text mit gewöhnlichem Leerzeichen.
        let words = numerator.pop().text + " " + name
        numerator.push((symbol: as-text(words), exponent: none, space: true, text: words))
      } else if known == none {
        numerator.push((symbol: as-text(name), exponent: exponent, space: true, text: if exponent == none { name }))
      } else {
        numerator.push((symbol: known.code, exponent: exponent, space: known.space))
      }
    }
  }
  if not found-unknown { return none }
  let plain(entries) = entries.map(entry => (symbol: entry.symbol, exponent: entry.exponent, space: entry.space))
  unify-format(plain(numerator), plain(denominator), per, " #h(0.166667em) ", space)
}

#let _qty-text(wert, einheit, named) = {
  if named.at("rawunit", default: false) { return unify-qty(wert, einheit, ..named) }
  let einheit = _unify-einheit(einheit)
  context {
    let code = _unbekannte-einheit(einheit, named.per, named.at("space", default: " #h(0.166667em) "))
    if code == none { unify-qty(wert, einheit, ..named) } else {
      unify-qty(wert, code, ..named, rawunit: true, space: "")
    }
  }
}

#let _unit-text(einheit, named) = {
  let einheit = _unify-einheit(einheit)
  context {
    let code = _unbekannte-einheit(einheit, named.per, "")
    if code == none { unify-unit(einheit, ..named) } else { eval("$" + code + "$") }
  }
}

#let _named-with-default-per(named) = {
  if named.at("per", default: none) == none {
    named + (per: "fraction")
  } else {
    named
  }
}

/// Erstellt einen QR-Code mit schulfreundlichen Standardwerten.
///
/// Dünne Wrapper-Funktion um `zebra`'s `qrcode`. Der Hintergrund ist
/// standardmäßig transparent, damit sich der QR-Code in farbige Boxen
/// einfügt. Wird intern u. a. von `qrbox()` und `arbeitsblatt()` verwendet.
///
/// - ..args (any): Positionargumente an `qrcode` weitergereicht (z. B. URL).
/// - light-color (color): Hintergrundfarbe der hellen QR-Felder. Standard: vollständig transparent.
/// - dark-color (color): Vordergrundfarbe der dunklen QR-Felder. Standard: `black`.
/// - alt (string): Alternativtext für Barrierefreiheit.
/// - background (color): Alter Name für `light-color` (frühere Versionen).
/// -> content
#let qr-code(..args, light-color: white.transparentize(100%), dark-color: black, alt: "", background: none) = {
  let hell = if background != none { background } else { light-color }
  qr-code-zebra(..args, fill: dark-color, background-fill: hell)
}

/// Wrapper um `unify`'s `qty` mit Rückwärtskompatibilität zu `fancy-units`.
///
/// Alte Aufrufe wie `#qty[9.81][m/s^2]` übergeben in Typst `content`. Diese
/// Werte werden in Strings konvertiert und an `unify.qty` weitergereicht.
/// Unterstützt weiterhin auch die Kurzschreibweise mit zwei
/// Positionsargumenten:
///
/// ```typ
/// #qty[9.81][m/s^2]   // alte fancy-units-Syntax
/// #qty("9.81", "m/s^2") // Kurzschreibweise
/// ```
///
/// - ..args (any): Weitergegeben an `unify.qty`.
/// -> content
#let qty(..args) = {
  let positional = args.pos()
  let named = _named-with-default-per(args.named())
  if positional.len() == 2 {
    let value = _to-unify-str(positional.at(0))
    let unit = _to-unify-str(positional.at(1))
    return _qty-text(value, unit, named)
  } else {
    return unify-qty(..positional, ..named)
  }
}

/// Wrapper um `unify`'s `num` mit Rückwärtskompatibilität zu `fancy-units`.
///
/// Wie `qty`, aber für reine Zahlen ohne Einheit. Alte Aufrufe mit
/// `#num[...]` werden als String weitergegeben.
///
/// ```typ
/// #num[3.14]          // alte fancy-units-Syntax
/// #num("3.14")        // Kurzschreibweise
/// ```
///
/// - ..args (any): Weitergegeben an `unify.num`.
/// -> content
#let num(..args) = {
  let positional = args.pos()
  if positional.len() == 1 {
    let named = args.named()
    let value = _to-unify-str(positional.at(0))
    if named != () { return unify-num(value, ..named) }
    return unify-num(value)
  } else {
    return unify-num(..args)
  }
}

/// Wrapper um `unify`'s `unit` mit Rückwärtskompatibilität zu `fancy-units`.
///
/// Wie `qty`, aber für reine Einheiten ohne Zahlenwert. Alte Aufrufe mit
/// `#unit[...]` werden als String weitergegeben.
///
/// ```typ
/// #unit[N/m^2]        // alte fancy-units-Syntax
/// #unit("N/m^2")      // Kurzschreibweise
/// ```
///
/// - ..args (any): Weitergegeben an `unify.unit`.
/// -> content
#let unit(..args) = {
  let positional = args.pos()
  let named = _named-with-default-per(args.named())
  if positional.len() == 1 {
    let value = _to-unify-str(positional.at(0))
    return _unit-text(value, named)
  } else {
    return unify-unit(..positional, ..named)
  }
}

#let print-state = state("print", false)

// Aktive Bundle-Scope-Kennung. Als State (statt Closure), damit verschachtelte
// Aufrufe (z. B. eine zweite Klassenarbeit innerhalb des Varianten-Dokuments
// der ersten) die dokumentlokale Referenz-Auflösung erben.
#let _state_ab_scope = state("ab-scope", none)

/// Maße der unterstützten Papierformate im Hochformat (Breite, Höhe).
///
/// Typst kennt die Formate nur als Namen; für den Zweifach-Modus werden die
/// Zahlen gebraucht, um die A5-Rahmen exakt zu bemaßen.
#let _papier-masse = (
  a3: (297mm, 420mm),
  a4: (210mm, 297mm),
  a5: (148mm, 210mm),
  a6: (105mm, 148mm),
)

/// Nächstgrößeres Format – zwei davon ergeben einen Bogen der Zielgröße.
#let _papier-groesser = (a6: "a5", a5: "a4", a4: "a3")

/// Zählt die expliziten Seitenumbrüche in einem Inhaltsbaum.
///
/// Der Zweifach-Modus schätzt die Spaltenzahl aus der gemessenen Höhe. Ein
/// `pagebreak()` ist aber höhenlos und schiebt den Inhalt trotzdem eine
/// Spalte weiter – die Schätzung fiele also zu klein aus und der Überhang
/// würde stillschweigend abgeschnitten. Jeder Umbruch zählt darum als eine
/// zusätzliche Spalte. Umbrüche in `context`-Blöcken bleiben unsichtbar;
/// dagegen sichert die Kontrolle nach der Sonde ab.
#let _umbrueche-zaehlen(c) = {
  if type(c) != content { return 0 }
  if c.func() == pagebreak { return 1 }
  let felder = c.fields()
  let summe = 0
  for name in ("children", "child", "body") {
    if name in felder {
      let wert = felder.at(name)
      summe += if type(wert) == array {
        wert.map(_umbrueche-zaehlen).sum(default: 0)
      } else {
        _umbrueche-zaehlen(wert)
      }
    }
  }
  summe
}

/// Löst die Margin-Angabe einer Seite zu allen vier Rändern auf.
///
/// `set page(margin: ...)` erlaubt eine Länge, `x`/`y`, `left`/`right`,
/// `inside`/`outside` und `rest`. Im Zweifach-Rahmen gibt es keine Bindung,
/// daher wird `inside` wie `left` und `outside` wie `right` behandelt.
#let _margin-aufloesen(m) = {
  if type(m) != dictionary { return (left: m, right: m, top: m, bottom: m) }
  let rest = m.at("rest", default: 0cm)
  let x = m.at("x", default: rest)
  let y = m.at("y", default: rest)
  (
    left: m.at("left", default: m.at("inside", default: x)),
    right: m.at("right", default: m.at("outside", default: x)),
    top: m.at("top", default: y),
    bottom: m.at("bottom", default: y),
  )
}

/// Rendert genau ein Arbeitsblatt-Dokument (eine Variante).
///
/// Dies ist der bisherige Kern von `arbeitsblatt()`. Normalerweise wird statt
/// dieser Funktion die Show-Rule `arbeitsblatt()` verwendet, die im
/// Bundle-Export (Typst 0.15+) automatisch mehrere Varianten als eigene
/// Ausgabedateien erzeugt und außerhalb des Bundles direkt hierher
/// durchreicht. `arbeitsblatt-einzeln` ist öffentlich, damit aufbauende
/// Pakete (z. B. `klassenarbeit`) innerhalb ihrer eigenen
/// Bundle-Dokumente eine einzelne Variante rendern können.
///
/// Parameter wie bei `arbeitsblatt()`, zusätzlich:
///
/// - zweifach (boolean): Legt jede Seite zweimal auf einen Bogen der nächsten
///   Größe (A5 → A4), getrennt durch eine gestrichelte Schnittlinie. Setzt
///   `print: true` voraus, da die Digitalfassung eine endlos hohe Seite hat.
///   Standard: `false`.
/// - scope (string, none): Eindeutige Kennung des Varianten-Dokuments im
///   Bundle. Wenn gesetzt, werden alle Aufgaben-Zähler und -Zustände am
///   Dokumentanfang zurückgesetzt, Anfang/Ende des Dokuments mit
///   Marker-Labels versehen und Referenzen (`@label`) dokumentlokal
///   aufgelöst (im Bundle sind Labels global, gleicher Inhalt in mehreren
///   Varianten erzeugt also Duplikate). Standard: `none`.
/// -> function
#let arbeitsblatt-einzeln(
  title: "",
  class: "",
  paper: "a4",
  print: false,
  duplex: true,
  workspaces: true,
  theme: none,
  akzent: auto,
  font-size: auto,
  font: auto,
  math-font: auto,
  title-font-size: auto,
  figure-font-size: 9pt,
  landscape: false,
  custom-header: none,
  teilaufgabe-numbering: "a)",
  page-settings: (:),
  loesungen: "false",
  materialien: "seiten",
  punkte: "keine",
  aufgaben-shortcodes: "teilaufgaben",
  copyright: none,
  zweifach: false,
  scope: none,
  // Bibliotheks-Metadaten (alle optional, siehe <ab-meta>)
  fach: none,
  thema: none,
  jahrgang: (),
  stufe: none,
  niveau: none,
  typ: none,
  stichworte: (),
  kerncurriculum: (),
  stand: none,
  ..args,
  body,
) = {
  let title = _titel-inline(title)
  let class = _titel-inline(class)
  // Optionswerte prüfen: Tippfehler sollen auffallen, statt still ein
  // anderes Verhalten zu erzeugen (z. B. Lösungen in der Schülerfassung).
  let _pruefe(name, wert, erlaubt) = assert(
    wert in erlaubt,
    message: "arbeitsblatt: ungültiger Wert für `" + name + "`: " + repr(wert) + " – erlaubt: " + erlaubt.map(repr).join(", "),
  )
  _pruefe("loesungen", loesungen, ("keine", "false", false, none, "sofort", "folgend", "seite", "seiten", "nur", "reinquetschen"))
  _pruefe("materialien", materialien, ("keine", "false", false, none, "sofort", "folgend", "seite", "seiten", "reinquetschen"))
  _pruefe("punkte", if type(punkte) == dictionary { punkte.at("anzeige", default: "aufgaben") } else { punkte }, ("keine", "aufgaben", "teilaufgaben", "alle", "keine-summe"))
  if type(punkte) == dictionary {
    _pruefe("punkte.position", punkte.at("position", default: "ende"), ("ende", "rand"))
  }
  _pruefe("aufgaben-shortcodes", aufgaben-shortcodes, ("keine", "aufgaben", "teilaufgaben", "alle"))
  _pruefe("teilaufgabe-numbering", teilaufgabe-numbering, ("a)", "1."))
  // Unbekannte benannte Argumente (meist Tippfehler wie `aufgaben-shortcode`)
  // würden sonst still verschluckt.
  let unbekannt = args.named().keys().filter(k => k not in ("header-ascent",))
  assert(
    unbekannt.len() == 0,
    message: "arbeitsblatt: unbekannte Option(en): " + unbekannt.map(k => "`" + k + "`").join(", ") + " – Tippfehler?",
  )

  // Theme auflösen: `none` = klassische Darstellung wie bis 0.3.x. Explizit
  // gesetzte Schriftparameter haben Vorrang vor dem Theme.
  let th = _theme-aufloesen(theme, akzent, class)
  let schrift = if th != none { th.at("schrift", default: (:)) } else { (:) }
  if font == auto { font = schrift.at("text", default: "Myriad Pro") }
  if math-font == auto { math-font = schrift.at("mathe", default: "Fira Math") }
  if font-size == auto { font-size = schrift.at("groesse", default: 12pt) }
  if title-font-size == auto { title-font-size = schrift.at("titel", default: 16pt) }
  let _liste(x) = if type(x) == array { x } else { (x,) }
  font = (.._liste(font), "Fira Sans", "New Computer Modern Sans", "DejaVu Sans")
  math-font = (.._liste(math-font), "New Computer Modern Sans Math")
  // Set document title and authors in metadata
  // Set font and text properties
  set par(justify: true, leading: 0.65em, linebreaks: "optimized")

  add-unit("Watt hours", "Wh", "upright(\"Wh\")")

  set text(font-size, font: font, hyphenate: true, lang: "de")
  show math.equation: set text(font: math-font)

  show math.equation: it => {
    show regex("\d+\.\d+"): num => num.text.replace(".", ",")
    it
  }

  show ref: it => context {
    // Im Bundle existiert dasselbe Label in jedem Varianten-Dokument.
    // `it.element` liefert dann `none`, daher dokumentlokal zwischen den
    // Scope-Markern auflösen. Der Scope kommt aus dem State, damit auch
    // verschachtelte Vorlagen-Aufrufe ihn erben.
    let scope = _state_ab_scope.get()
    let el = if scope == none {
      it.element
    } else {
      let kandidaten = query(
        selector(it.target)
          .after(std.label("_ab-start-" + scope), inclusive: false)
          .before(std.label("_ab-ende-" + scope), inclusive: false),
      )
      if kandidaten.len() == 0 {
        // Ziel existiert nicht in diesem Varianten-Dokument (z. B. wird das
        // Material im Lösungsmodus "nur" nie angezeigt). Bundle-weit suchen:
        // Da alle Varianten denselben Inhalt rendern, stimmt die Nummerierung
        // des ersten Treffers.
        kandidaten = query(selector(it.target))
      }
      if kandidaten.len() > 0 { kandidaten.first() } else { none }
    }
    if el != none and el.func() == figure and el.kind == "material" {
      {
        let current-aufgabe = _state_current_material_aufgabe.at(el.location())
        let material-index = _state_current_material_index.at(el.location())

        // Fallback falls nicht in Material-Sektion
        if current-aufgabe == 0 {
          current-aufgabe = _counter_aufgaben.get().at(0)
          material-index = counter(figure.where(kind: "material")).at(el.location()).first()
        }

        link(el.location(), "M" + str(current-aufgabe) + "-" + numbering("A", material-index))
      }
    } else if el != none and el.func() == figure and el.kind == "teilaufgabe" {
      {
        let nummer = if _state_options.get().at("teilaufgabe-numbering", default: "1.") == "1." {
          numbering(
            "1.1",
            counter(figure.where(kind: "aufgabe")).at(el.location()).first(),
            counter(figure.where(kind: "teilaufgabe")).at(el.location()).first(),
          )
        } else if _state_options.get().at("teilaufgabe-numbering", default: "1.") == "a)" {
          numbering("a)", counter(figure.where(kind: "teilaufgabe")).at(el.location()).first())
        }
        link(el.location(), nummer)
      }
    } else if el != none and el.func() == figure and (el.kind == image or el.kind == table) {
      // Wie in der Beschriftung: Abbildungen "A", Tabellen "T".
      let kuerzel = if el.kind == table { "T" } else { "A" }
      if scope == none {
        kuerzel + it
      } else {
        link(el.location(), kuerzel + str(counter(figure.where(kind: el.kind)).at(el.location()).first()))
      }
    } else if scope != none and el != none and el.func() == heading {
      // Dokumentlokale Überschriften-Referenz im Bundle
      link(el.location(), if el.numbering != none {
        numbering(el.numbering, ..counter(heading).at(el.location()))
      } else {
        el.body
      })
    } else if scope != none and query(selector(it.target)).len() > 1 {
      // Bundle mit dupliziertem Label und unbekanntem Zieltyp: Die
      // Standard-Referenz würde hart fehlschlagen, daher bestmöglicher
      // Ersatz als Link auf den dokumentlokalen Treffer.
      if el != none and el.func() == figure {
        link(el.location(), str(counter(figure.where(kind: el.kind)).at(el.location()).first()))
      } else if el != none {
        link(el.location(), text(red)[#it.target])
      } else {
        text(red)[#it.target]
      }
    } else {
      // Other references as usual.
      it
    }
  }

  let header(title: none, class: none, font-size: 16pt, copyright: none) = {
    text(font-size, weight: "semibold")[#title]
    h(1fr)

    if copyright != none {
      box(qr-code(copyright, width: 0.9em, dark-color: rgb("#828282"), alt: "QR-Code für Copyright-Informationen"))
      h(0.5em)
    }

    text(
      font-size,
      weight: "semibold",
      fill: luma(130),
    )[#class]
    move(dy: -.4em, line(length: 100%, stroke: 0.5pt + luma(200)))
  }

  context {
    let header-height = measure(custom-header, width: page.width).height

    // Kopfzeile als Wert – wird von der Seitenkopfzeile und (im
    // Zweifach-Modus) von jedem A5-Rahmen gebraucht.
    let kopfzeile = if custom-header == none and th != none and th.at("kopf", default: none) != none {
      {
        // Titel im Theme-Kopf nicht trennen
        set text(hyphenate: false)
        (th.kopf)(title: title, class: class, copyright: copyright, font-size: title-font-size)
      }
    } else if custom-header == none {
      header(title: title, class: class, font-size: title-font-size, copyright: copyright)
    } else {
      custom-header
    }

    // Margin-Logik: Prüfe zuerst page-settings.margin, dann Standard-Margins
    let seiten-margin = if "margin" in page-settings.keys() {
      // Wenn explizit ein Margin in page-settings gesetzt wurde, verwende dieses
      // `top` kann auch über `y` oder `rest` gesetzt sein.
      let top = if type(page-settings.margin) == dictionary {
        let m = page-settings.margin
        m.at("top", default: m.at("y", default: m.at("rest", default: 0cm)))
      } else {
        page-settings.margin
      }
      let values = page-settings.margin
      let _ = if type(values) == dictionary {
        values.insert("top", top + header-height)
      }
      values
    } else {
      // Ansonsten verwende die Standard-Margins basierend auf print/landscape/duplex
      // Themes können den oberen und unteren Rand vorgeben (größerer Kopf,
      // Fußzeile mit Seitenzahl).
      let rand = if th != none { th.at("rand", default: (:)) } else { (:) }
      let oben = rand.at("top", default: if print { 2.3cm } else { 2.2cm })
      // Seitenränder: innen (Heftrand) und außen; ein Theme kann den äußeren
      // Rand vergrößern, z. B. für eine Randleiste. Ohne Druck und im
      // Querformat gilt 1,75 cm, außen mindestens so viel wie gewünscht.
      let innen = rand.at("innen", default: 2.25cm)
      let aussen = rand.at("aussen", default: 1.25cm)
      let x-rechts = calc.max(1.75cm, aussen)
      // Theme-Kopf: Rand aus der gemessenen Kopfhöhe, damit auch zweizeilige
      // Titel nicht oben aus der Seite ragen. kopf-oben = Abstand Blattkante –
      // Kopf, header-ascent = Abstand Kopf – Text.
      if th != none and custom-header == none and th.at("kopf", default: none) != none {
        let masse = _papier-masse.at(paper, default: _papier-masse.a4)
        let seitenrand = if print and not landscape { innen + aussen } else { 1.75cm + x-rechts }
        let breite = (if landscape { masse.at(1) } else { masse.at(0) }) - seitenrand
        let kopf-h = measure(block(width: breite, kopfzeile)).height
        oben = rand.at("kopf-oben", default: 1.2cm) + kopf-h + th.at("header-ascent", default: 0.8cm)
      }
      let unten = rand.at("bottom", default: 1cm)
      if print {
        if landscape {
          (top: oben + header-height, left: 1.75cm, right: x-rechts, bottom: unten)
        } else {
          if duplex {
            (top: oben + header-height, inside: innen, outside: aussen, bottom: unten)
          } else {
            (top: oben + header-height, left: innen, right: aussen, bottom: unten)
          }
        }
      } else {
        (top: oben + header-height, left: 1.75cm, right: x-rechts, bottom: unten)
      }
    }

    // Set page properties
    // Seiteneinrichtung: im Zweifach-Modus der nächstgrößere Bogen ohne
    // Ränder – Kopfzeile und Ränder zeichnet dann jeder A5-Rahmen selbst.
    let seiten-args = if zweifach {
      (
        paper: _papier-groesser.at(paper, default: "a4"),
        flipped: not landscape,
        margin: 0pt,
        header: none,
        footer: none,
      )
    } else {
      (
          paper: paper,
          ..if not print {
            if landscape {
              (width: auto)
            } else {
              (height: auto)
            }
          },
          flipped: landscape,
          header-ascent: if "header-ascent" in args.named().keys() {
            args.named().at("header-ascent")
          } else if th != none and "header-ascent" in th {
            th.header-ascent
          } else {
            20%
          },
          margin: seiten-margin,
          header: kopfzeile,
          ..if th != none and th.at("fuss", default: none) != none and print {
            (footer: (th.fuss)(duplex: duplex), footer-descent: th.at("footer-descent", default: 30%))
          },
          ..if th != none and th.at("hintergrund", default: none) != none {
            let oben = if type(seiten-margin) == dictionary { seiten-margin.at("top", default: 2.3cm) } else { seiten-margin }
            (background: (th.hintergrund)(print: print, oben: oben, rand: seiten-margin))
          },
          // Alle anderen page-settings außer margin anwenden
          ..{
            let filtered-settings = (:)
            for (key, value) in page-settings.pairs() {
              if key != "margin" {
                filtered-settings.insert(key, value)
              }
            }
            filtered-settings
          },
      )
    }
    set page(..seiten-args)

    set-options((
      "loesungen": loesungen,
      "materialien": materialien,
      "workspaces": workspaces,
      "punkte": punkte,
      "print": print,
      "teilaufgabe-numbering": teilaufgabe-numbering,
    ))

    print-state.update(_ => {
      print
    })

    // Bibliotheks-Metadaten für `typst query '<ab-meta>' --field value`.
    // Wird immer ausgegeben, auch wenn nichts gesetzt ist – so lassen sich
    // ungetaggte Blätter maschinell finden. `metadata` ist unsichtbar und
    // beeinflusst das Layout nicht.
    [#metadata((
      titel: title,
      klasse: class,
      fach: fach,
      thema: thema,
      jahrgang: jahrgang,
      stufe: stufe,
      niveau: niveau,
      typ: typ,
      stichworte: stichworte,
      kerncurriculum: kerncurriculum,
      stand: stand,
    )) #std.label("ab-meta")]

    // Bundle-Variante: Anfang markieren und alle Aufgaben-Zustände
    // zurücksetzen, da States/Counter im Bundle global sind.
    if scope != none {
      _state_ab_scope.update(scope)
      [#metadata("arbeitsblatt-start") #std.label("_ab-start-" + scope)]
    }

    // Inhalt als Wert: im Normalfall einmal ausgegeben, im Zweifach-Modus
    // je Rahmen erneut instanziiert. `reset-aufgaben()` steht bewusst
    // innerhalb, damit jede Kopie wieder bei Aufgabe 1 beginnt.
    let inhalt = {
      reset-aufgaben()
      _state_theme.update(_ => th)
      show: if th != none and th.at("setup", default: none) != none { th.setup } else { it => it }
      // Lückentexte je Fassung wie in einem einzelnen Dokument mischen.
      iaword-neu()
      // Setting captions and numberings for figures
      set figure(numbering: "1", supplement: none)
      // Digitale Fassung mit automatischer Seitenhöhe: Typst 0.15 lässt die
      // Blöcke um ein v(1fr) überlappen, statt den Abstand wegfallen zu lassen.
      // Blätter für den Druck nutzen v(1fr) oft - digital wird daraus ein
      // kleiner Abstand.
      show v: it => if not print and not landscape and not zweifach and type(it.amount) == fraction {
        v(0.65em, weak: true)
      } else { it }

      show figure.where(kind: image).or(figure.where(kind: table)): it => {
        let type = repr(it.kind)
        let supplement = ("image": "A", "table": "T").at(type, default: "M")
        let number = counter(figure.where(kind: it.kind)).get().first()
        it.body
        context {
          if it.caption != none {
            align(center)[
              #v(5pt)
              #align(left, grid(
                columns: 2,
                column-gutter: 0.5em,
                text(size: figure-font-size, grid(
                  columns: 2,
                  align: top,
                  column-gutter: 0.25em,
                  [*#supplement#number:*], it.caption,
                )),
              ))
            ]
          }
        }
      }

      show figure.where(kind: "material"): it => {
        context {
          let current-aufgabe = _state_current_material_aufgabe.get()
          let material-index = _state_current_material_index.get()

          // Fallback falls nicht in Material-Sektion
          if current-aufgabe == 0 {
            current-aufgabe = _counter_aufgaben.get().at(0)
            material-index = counter(figure.where(kind: "material")).at(it.location()).first()
          }

          let thm_num = "M" + str(current-aufgabe) + "-" + numbering("A", material-index)

          align(center)[
            #it.body
            #v(5pt)
            #align(left, grid(
              columns: 2,
              column-gutter: 0.5em,
              text(size: figure-font-size, strong(thm_num) + ":"), text(size: figure-font-size, it.caption),
            ))
          ]
        }
      }

      show figure.where(kind: "teilaufgabe"): it => align(
        left,
        _teilaufgabe-umbruch(it.body),
      )

      show: codly-init.with()
      codly(display-name: false)
      set raw(syntaxes: "processing.sublime-syntax")

      show heading.where(level: 1): it => if aufgaben-shortcodes in ("alle", "aufgaben") {
        set text(font-size, weight: 700)
        aufgabe(title: it.body, large: true)[]
      } else { block(below: 0.75em, it) }
      show enum.item: it => context {
        if aufgaben-shortcodes in ("alle", "teilaufgaben") and not _state_in_loesung.get() {
          teilaufgabe(it.body)
        } else {
          it
        }
      }

      body

      // "nur"-Modus: restliche Lösungen ausgeben (die vorherigen wurden
      // jeweils beim Beginn der nächsten Aufgabe angezeigt; idempotent).
      context if loesungen == "nur" {
        show-offene-loesungen()
      }

      // To show materials on a separate page
      context if materialien in ("seite", "reinquetschen") and _state_aufgaben.get().len() > 0 {
        show-materialien()
      }
      // To show solutions on a seperate page
      context if loesungen in ("seite", "seiten", "reinquetschen") and _state_aufgaben.get().len() > 0 {
        show-loesungen()
      }
    }

    // Ausgabe: entweder als normaler Seitenfluss – oder im Zweifach-Modus
    // jede A5-Seite zweimal auf einem Bogen der nächsten Größe.
    if not zweifach {
      inhalt
    } else {
      let masse = _papier-masse.at(paper, default: none)
      if masse == none {
        panic(
          "zweifach unterstützt nur "
            + _papier-masse.keys().join(", ")
            + " – erhalten: "
            + repr(paper),
        )
      }
      let (blatt-b, blatt-h) = if landscape { (masse.at(1), masse.at(0)) } else { masse }
      let stapeln = blatt-b > blatt-h
      let rand = _margin-aufloesen(seiten-margin)
      let ib = blatt-b - rand.left - rand.right
      let ih = blatt-h - rand.top - rand.bottom
      let steg = 20mm

      // Kopfzeile sitzt im oberen Rand, genau so weit über dem Textbereich,
      // wie `header-ascent` es auf einer echten Seite vorgibt.
      let ascent = if "header-ascent" in args.named().keys() {
        args.named().at("header-ascent")
      } else {
        20%
      }
      let kopf-h = measure(kopfzeile, width: ib).height
      let kopf-dy = rand.top - (if type(ascent) == ratio { ascent * rand.top } else { ascent }) - kopf-h

      // Explizite Seitenumbrüche sind in Containern verboten – als
      // Spaltenumbrüche wirken sie hier aber genau richtig, denn eine Spalte
      // ist eine A5-Seite. Das deckt `page(..)` ohne Argumente gleich mit ab:
      // Das ist intern nichts anderes als zwei schwache Seitenumbrüche um den
      // Inhalt herum.
      let inhalt-sp = {
        show pagebreak: it => colbreak(weak: it.at("weak", default: false))
        inhalt
      }

      // Spalten in A5-Textmaßen brechen zeilengenau wie echte Seiten, also
      // entspricht jede Spalte einer A5-Seite. Wie viele es sind, verrät eine
      // unsichtbare Sonde mit Reserve: In welcher Spalte endet der Inhalt?
      let nmax = (
        calc.ceil(measure(block(width: ib, inhalt-sp)).height / ih)
          + _umbrueche-zaehlen(inhalt-sp)
          + 2
      )
      let sonde = place(
        top + left,
        box(width: 0pt, height: 0pt, clip: true, block(
          width: nmax * ib + (nmax - 1) * steg,
          height: ih,
          {
            // Referenz auf die Oberkante der Spalten. `place` steht außerhalb
            // des Flusses und lässt die erste Spalte darum leer – ein
            // führender schwacher Umbruch wird weiterhin verschluckt.
            place(top + left, [#metadata(none)#std.label("_zweifach-oben")])
            columns(nmax, gutter: steg, {
              inhalt-sp
              [#metadata(none)#std.label("_zweifach-ende")]
            })
          },
        )),
      )

      context {
        let treffer = query(std.label("_zweifach-ende"))
        let oben = query(std.label("_zweifach-oben"))
        let ende = if treffer.len() > 0 { treffer.last().location().position() } else { none }
        let spalte = if ende == none { 1 } else { calc.floor(ende.x / (ib + steg)) + 1 }

        // Die Sonde hat Reserve. Endet der Inhalt trotzdem in ihrer letzten
        // Spalte, ist er dort angeschlagen und der Rest fiele ohne Warnung
        // weg – lieber laut abbrechen als Material verlieren. Die Prüfung
        // steht bewusst vor der Leerspalten-Korrektur: sonst könnte deren
        // Abzug einen abgeschnittenen Inhalt unter die Schwelle drücken.
        if spalte >= nmax {
          panic(
            "zweifach: Der Inhalt passt nicht in die Messsonde von "
              + str(nmax)
              + " Seiten und würde abgeschnitten. Seitenumbrüche innerhalb "
              + "eines `context`-Blocks lassen sich vorab nicht zählen – "
              + "steht einer dort, hilft es, ihn nach außen zu ziehen.",
          )
        }

        // Ein Seitenumbruch am Ende des Inhalts – etwa der, den `page(..)`
        // hinter seinem Körper mitschickt – schiebt die Endmarke in eine
        // frische Spalte. Im Seitenfluss verwirft Typst so einen Umbruch,
        // hier bliebe sonst ein leerer Bogen übrig. Erkennbar ist der Fall
        // daran, dass die Marke ganz oben in ihrer Spalte sitzt, also nichts
        // vor ihr steht.
        let n = if (
          ende != none
            and spalte > 1
            and oben.len() > 0
            and ende.y - oben.last().location().position().y < 1pt
        ) { spalte - 1 } else { spalte }

        let spalten = block(
          width: n * ib + (n - 1) * steg,
          height: ih,
          columns(n, gutter: steg, inhalt-sp),
        )

        // Ein A5-Rahmen: Kopfzeile plus das Fenster auf Spalte k.
        //
        // Das Fenster reicht über den Textbereich hinaus bis an die
        // Seitenkanten: Unterlängen und `place(bottom: ..)` ragen auf einer
        // echten Seite in den Rand, und ein Schnitt an der Textkante würde
        // sie kappen. Nach unten ist das gefahrlos, dort liegt nichts mehr.
        // Zur Seite reicht es höchstens bis zur Stegmitte, damit die
        // Nachbarspalte nicht hereinlugt. Oben bleibt es an der Textkante,
        // denn darüber sitzt die Kopfzeile.
        let ueber-l = calc.min(rand.left, steg / 2)
        let ueber-r = calc.min(rand.right, steg / 2)
        let rahmen(k) = block(width: blatt-b, height: blatt-h, {
          place(top + left, dx: rand.left, dy: kopf-dy, box(width: ib, kopfzeile))
          place(
            top + left,
            dx: rand.left - ueber-l,
            dy: rand.top,
            box(
              width: ib + ueber-l + ueber-r,
              height: ih + rand.bottom,
              clip: true,
              place(
                top + left,
                dx: ueber-l - k * (ib + steg),
                spalten,
              ),
            ),
          )
        })

        // Bogenmaße selbst rechnen: `page.width` liefert die unrotierte
        // Breite und ignoriert `flipped`.
        let ziel = _papier-masse.at(_papier-groesser.at(paper, default: "a4"))
        let (bogen-b, bogen-h) = if landscape { ziel } else { (ziel.at(1), ziel.at(0)) }
        let ox = (bogen-b - if stapeln { blatt-b } else { 2 * blatt-b }) / 2
        let oy = (bogen-h - if stapeln { 2 * blatt-h } else { blatt-h }) / 2

        for k in range(n) {
          place(top + left, dx: ox, dy: oy, rahmen(k))
          place(
            top + left,
            dx: ox + if stapeln { 0pt } else { blatt-b },
            dy: oy + if stapeln { blatt-h } else { 0pt },
            rahmen(k),
          )
          // Schnittlinie zwischen den beiden Kopien
          place(
            top + left,
            dx: if stapeln { 0pt } else { ox + blatt-b },
            dy: if stapeln { oy + blatt-h } else { 0pt },
            line(
              length: if stapeln { bogen-b } else { bogen-h },
              angle: if stapeln { 0deg } else { 90deg },
              stroke: (paint: luma(150), thickness: 0.4pt, dash: "dashed"),
            ),
          )
          if k + 1 < n { pagebreak() }
        }
      }

      // Sonde bewusst zuletzt: So zeigen Referenzen auf die sichtbaren
      // Kopien und nicht in die unsichtbare Messfassung.
      sonde
    }

    // Bundle-Variante: Ende des Varianten-Dokuments markieren
    if scope != none {
      [#metadata("arbeitsblatt-ende") #std.label("_ab-ende-" + scope)]
    }
  }
}

/// Vordefinierte Bundle-Varianten und ihre Options-Overrides.
#let _varianten-vorlagen = (
  druck: (print: true),
  digital: (print: false),
  loesung: (print: true, loesungen: "nur", workspaces: false),
  zweifach: (print: true, zweifach: true),
)

/// Normalisiert den `varianten`-Parameter zu einem Array aus
/// (Name, Overrides)-Paaren.
#let _varianten-aufloesen(varianten) = {
  if varianten == auto {
    (("digital", (:)), ("loesung", (:)))
  } else if type(varianten) == str {
    ((varianten, (:)),)
  } else if type(varianten) == array {
    varianten.map(name => (name, (:)))
  } else if type(varianten) == dictionary {
    varianten.pairs()
  } else {
    panic("varianten muss auto, ein String, ein Array oder ein Dictionary sein, erhalten: " + repr(varianten))
  }
}

/// Prüft, ob der Editor die Vorschau aller Varianten angefordert hat.
///
/// Gesteuert über den System-Input `vorschau=alle`, in VS Code via
/// `"tinymist.preview.sysInputs": { "vorschau": "alle" }`. Normale
/// Compile-Läufe setzen ihn nicht und bleiben damit eindokumentig.
#let _vorschau-alle-aktiv() = sys.inputs.at("vorschau", default: none) == "alle"

/// Erstellt ein Arbeitsblatt – die zentrale Show-Rule des Pakets.
///
/// Wird via `#show: arbeitsblatt.with(...)` angewendet und richtet Schrift,
/// Seitenformat, Kopfzeile, Aufgaben-Shortcodes, Lösungs- und Materialmodus
/// sowie die Bewertungsfunktionen ein.
///
/// Beim Bundle-Export (Typst 0.15+, `typst compile --features bundle
/// --format bundle`) erzeugt dieselbe Quelldatei automatisch mehrere
/// Ausgabedateien – standardmäßig `digital.pdf` und `loesung.pdf`. Über
/// `varianten:` lassen sich die Varianten wählen und pro Variante beliebige
/// Parameter überschreiben. Außerhalb des Bundles (normales
/// `typst compile`) verhält sich alles wie bisher und es entsteht genau ein
/// Dokument.
///
/// In der Tinymist-Preview lassen sich seit 0.3.1 alle Varianten
/// hintereinander anzeigen. Dazu muss der Editor `vorschau=alle` als
/// System-Input setzen (VS Code: `"tinymist.preview.sysInputs":
/// { "vorschau": "alle" }`). Normales `typst compile` bleibt davon
/// unberührt und erzeugt weiterhin genau ein Dokument – so landen die
/// Lösungen nicht versehentlich in der Druckfassung.
///
/// ```typ
/// #import "@schule/arbeitsblatt:0.4.0": *
///
/// #show: arbeitsblatt.with(
///   title: "Quadratische Funktionen",
///   class: "9a",
///   punkte: "alle",
///   // Bundle: Digital- und Lösungsfassung plus Druckfassung
///   varianten: ("druck", "digital", "loesung"),
/// )
///
/// = Grundlagen
/// + Bestimme die Nullstellen von $f(x) = x^2 - 4x + 3$.
///   #loesung[$x_1 = 1$, $x_2 = 3$]
/// ```
///
/// - title (string): Titel des Dokuments, erscheint in der Kopfzeile.
/// - class (string): Klassenbezeichnung (z. B. `"9a"` oder `"IF-11"`), rechts in der Kopfzeile.
/// - paper (string): Papierformat (z. B. `"a4"`, `"a5"`). Standard: `"a4"`.
/// - print (boolean): Druckmodus – aktiviert DIN-A4-Begrenzung und breitere Heftungsränder.
/// - duplex (boolean): Abwechselnde Seitenränder für beidseitigen Druck (wirkt nur mit `print: true`).
/// - workspaces (boolean): Ob Arbeitsbereiche (`workspace()`) angezeigt werden. Standard: `true`.
/// - theme (none, string, function, dictionary): Gestaltung des Blatts (seit
///   0.4.0): `none`/`"standard"` = klassisch wie bis 0.3.x, `"klar"`,
///   `"atlas"`, `"skizze"`, `"labor"`, `"kontur"`, `"leiste"`, `"riso"`,
///   `"bauhaus"`. Alle Befehle bleiben
///   gleich. Eigene Themes: Funktion `(akzent, class) => dictionary`, siehe
///   `themes.typ`. Standard: `none`.
/// - akzent (auto, color): Akzentfarbe eines Themes. `auto` = Fachfarbe aus
///   dem Klassenkürzel (`"MA-05"` → Mathe-Blau). Standard: `auto`.
/// - font-size (auto, length): Grundschriftgröße. `auto` = vom Theme, sonst `12pt`.
/// - font (auto, string): Primäre Textschrift. `auto` = vom Theme, sonst `"Myriad Pro"`.
/// - math-font (auto, string): Schriftart für Formeln. `auto` = vom Theme, sonst `"Fira Math"`.
/// - title-font-size (auto, length): Titelgröße in der Kopfzeile. `auto` = vom Theme, sonst `16pt`.
/// - figure-font-size (length): Schriftgröße für Abbildungsbeschriftungen. Standard: `9pt`.
/// - landscape (boolean): Querformat. Standard: `false`.
/// - custom-header (content, none): Eigene Kopfzeile; ersetzt den Standardkopf vollständig.
/// - teilaufgabe-numbering (string): Nummerierungsschema: `"a)"` (a, b, c…) oder `"1."` (1.1, 1.2…).
/// - page-settings (dictionary): Zusätzliche Argumente an `page` (z. B. `margin`, `columns`).
/// - loesungen (string): Lösungsmodus: `"keine"` | `"sofort"` | `"folgend"` | `"seite"` | `"seiten"` | `"nur"`.
/// - materialien (string): Materialmodus: `"sofort"` | `"seiten"` | `"reinquetschen"`.
/// - punkte (string): Punkteanzeige: `"keine"` | `"aufgaben"` | `"teilaufgaben"` | `"alle"`.
/// - aufgaben-shortcodes (string): Automatische Umwandlung: `"keine"` | `"aufgaben"` | `"teilaufgaben"` | `"alle"`.
/// - copyright (string, none): URL für Copyright-QR-Code in der Kopfzeile. Standard: `none`.
/// - zweifach (boolean): Jede Seite zweimal auf einem Bogen der nächsten
///   Größe (Kopiervorlage zum Zerschneiden). Standard: `false`.
/// - varianten (auto, string, array, dictionary): Bundle-Varianten. `auto` →
///   `("digital", "loesung")`. Vordefiniert: `"druck"`, `"digital"`,
///   `"loesung"`. Als Dictionary können pro Variante Parameter überschrieben
///   und eigene Varianten definiert werden, z. B.
///   `(druck: (punkte: "alle"), loesung: (:))`. Mit dem Override-Schlüssel
///   `datei:` lässt sich der Ausgabepfad einer Variante komplett ersetzen.
///   Wirkt im Bundle-Export und – bei gesetztem System-Input
///   `vorschau=alle` – in der Editor-Preview. Standard: `auto`.
/// - vorschau-alle (boolean): Ob die Editor-Preview alle Varianten
///   hintereinander zeigt, wenn der System-Input `vorschau=alle` gesetzt
///   ist. `false` zeigt auch dort nur ein Dokument. Ohne den System-Input
///   wirkungslos. Standard: `true`.
/// - dateiname (string, none): Präfix für die Ausgabedateien im Bundle
///   (z. B. `"quadratische-funktionen"` → `quadratische-funktionen-digital.pdf`).
///   Standard: `none`.
/// - fach (string, none): Fach, z. B. `"physik"`. Standard: `none`.
/// - thema (string, none): Pfad des Themas in der Materialbibliothek, z. B.
///   `"physik/energie/potentielle-energie"`. Standard: `none`.
/// - jahrgang (array): Jahrgangsstufen, in denen das Blatt eingesetzt wird,
///   z. B. `(9, 11)`. Bewusst eine Liste, damit dasselbe Material in mehreren
///   Stufen geführt werden kann. Standard: `()`.
/// - stufe (string, none): Bildungsstufe nach AMB: `"sek-1"` | `"sek-2"`.
///   Standard: `none`.
/// - niveau (string, none): `"einfuehrung"` | `"vertiefung"` | `"ea"` | `"ga"`.
///   Standard: `none`.
/// - typ (string, none): Materialart, z. B. `"arbeitsblatt"`, `"uebung"`,
///   `"stationsarbeit"`, `"klausur"`. Standard: `none`.
/// - stichworte (array): Freie Schlagworte. Standard: `()`.
/// - kerncurriculum (array): Bezüge zum Kerncurriculum. Standard: `()`.
/// - stand (string, none): Datum der letzten Überarbeitung, `"JJJJ-MM-TT"`.
///   Standard: `none`.
/// - ..args (any): Weitere benannte Argumente (z. B. `header-ascent`).
/// -> function
#let arbeitsblatt(
  title: "",
  class: "",
  paper: "a4",
  print: false,
  duplex: true,
  workspaces: true,
  theme: none,
  akzent: auto,
  font-size: auto,
  font: auto,
  math-font: auto,
  title-font-size: auto,
  figure-font-size: 9pt,
  landscape: false,
  custom-header: none,
  teilaufgabe-numbering: "a)",
  page-settings: (:),
  loesungen: "false",
  materialien: "seiten",
  punkte: "keine",
  aufgaben-shortcodes: "teilaufgaben",
  copyright: none,
  zweifach: false,
  varianten: auto,
  vorschau-alle: true,
  dateiname: none,
  // Bibliotheks-Metadaten (alle optional, siehe <ab-meta>)
  fach: none,
  thema: none,
  jahrgang: (),
  stufe: none,
  niveau: none,
  typ: none,
  stichworte: (),
  kerncurriculum: (),
  stand: none,
  ..args,
  body,
) = {
  let title = _titel-inline(title)
  let class = _titel-inline(class)
  let basis = (
    title: title,
    class: class,
    paper: paper,
    print: print,
    duplex: duplex,
    workspaces: workspaces,
    theme: theme,
    akzent: akzent,
    font-size: font-size,
    font: font,
    math-font: math-font,
    title-font-size: title-font-size,
    figure-font-size: figure-font-size,
    landscape: landscape,
    custom-header: custom-header,
    teilaufgabe-numbering: teilaufgabe-numbering,
    page-settings: page-settings,
    loesungen: loesungen,
    materialien: materialien,
    punkte: punkte,
    aufgaben-shortcodes: aufgaben-shortcodes,
    copyright: copyright,
    zweifach: zweifach,
    fach: fach,
    thema: thema,
    jahrgang: jahrgang,
    stufe: stufe,
    niveau: niveau,
    typ: typ,
    stichworte: stichworte,
    kerncurriculum: kerncurriculum,
    stand: stand,
  ) + args.named()

  context if target() == "bundle" {
    let praefix = if dateiname != none { dateiname + "-" } else { "" }
    for (name, overrides) in _varianten-aufloesen(varianten) {
      let opts = basis + _varianten-vorlagen.at(name, default: (:)) + overrides
      let pfad = opts.at("datei", default: praefix + name + ".pdf")
      let _ = if "datei" in opts { opts.remove("datei") }
      document(
        pfad,
        ..if opts.title not in ("", none, []) { (title: [#opts.title]) },
        arbeitsblatt-einzeln(..opts, scope: praefix + name, body),
      )
    }
  } else if vorschau-alle and _vorschau-alle-aktiv() {
    // Editor-Preview: alle Varianten hintereinander, damit auch die
    // Lösungsfassung beim Schreiben sichtbar ist. Absichtlich an den
    // System-Input gekoppelt und nicht an das paged-Target – sonst
    // würden die Lösungen auch bei normalem `typst compile` mitlaufen.
    for (name, overrides) in _varianten-aufloesen(varianten) {
      let opts = basis + _varianten-vorlagen.at(name, default: (:)) + overrides
      let _ = if "datei" in opts { opts.remove("datei") }
      arbeitsblatt-einzeln(..opts, scope: name, body)
    }
  } else {
    arbeitsblatt-einzeln(..basis, body)
  }
}

/// Erzeugt eine Lücke für Lückentexte.
///
/// Zeigt `body` unsichtbar an und unterstreicht ihn, sodass eine ausgefüllte
/// Leerstelle entsteht. Ideal für Einsetzübungen.
///
/// ```typ
/// Die Hauptstadt ist #lücke[Berlin].
/// Der Wert ist #lücke(tight: true)[42].
/// ```
///
/// - body (content): Text, der die Lücke ausfüllt (bestimmt die Breite).
/// - tight (boolean): Kompaktmodus ohne seitlichen Einzug. Standard: `false`.
/// -> content
#let lücke(body, tight: false) = {
  box(
    move(
      dy: 0.33em,
      box(
        stroke: (bottom: 0.5pt),
        [
          #if not tight {
            h(2em)
          }
          #hide(body)
        ],
      ),
    ),
  )
}

/// Ob gerade eine Lösungsfassung gesetzt wird (`loesungen` nicht `"keine"`/`"false"`).
///
/// Für Stellen, an denen `lsg` nicht passt, weil kein Inhalt entsteht –
/// etwa zusätzliche Beschriftungen in einem cetz-Plot. Braucht `context`.
///
/// ```typ
/// #context canvas({
///   plot.plot({
///     plot.add(x => x * x, domain: (-2, 2))
///     if loesungsmodus() { plot.annotate({ draw.content((1, 1), [$f$]) }) }
///   })
/// })
/// ```
/// -> boolean
#let loesungsmodus() = {
  // Positiv prüfen: Ein unbekannter Wert (Tippfehler) darf keine Lösungen
  // in die Schülerfassung drucken.
  state("options", (:)).get().at("loesungen", default: "keine") in ("sofort", "folgend", "seite", "seiten", "nur", "reinquetschen")
}

/// Inhalt, der nur in den Lösungsfassungen erscheint – etwa ausgefüllte
/// Tabellenwerte oder die Nummern einer Zuordnung.
///
/// Anders als `loesung[...]` steht der Inhalt an Ort und Stelle, nicht in einem
/// Lösungskasten. Ohne Lösungsmodus (`loesungen: "keine"`/`"false"`) bleibt der
/// Platz frei, damit sich das Layout zwischen Blatt und Lösung nicht verschiebt;
/// mit `platz: false` fällt er weg (für Beschriftungen wie „2:“). Mit `sonst:`
/// steht im Blatt stattdessen anderer Inhalt – etwa Schreiblinien, wo die
/// Lösung einen Satz oder eine Skizze zeigt.
///
/// ```typ
/// #table(columns: 3, [$x$], [1], [2], [$x^2$], lsg[1], lsg[4])
/// #box[#lsg(platz: false)[*2:* ]$f(x) = x^8$]
/// #lsg(sonst: linien(2))[Die Graphen sind gespiegelt.]
/// ```
///
/// - body (content): Der Lösungsinhalt.
/// - platz (boolean): Platz im Blatt freihalten. Standard: `true`.
/// - sonst (content, none): Inhalt nur für das Blatt; ersetzt den freien Platz. Standard: `none`.
/// -> content
#let lsg(body, platz: true, sonst: none) = context {
  if loesungsmodus() { body } else if sonst != none { sonst } else if platz {
    hide(body)
  }
}

/// Rendert Teilaufgaben in einem mehrspaltigen Raster.
///
/// Wie `teilaufgaben` aus `@schule/mathematik:0.0.2`, aber mit `loesung` und
/// `teilaufgabe` aus `@schule/aufgaben:0.3.1`. Die Fassung in mathematik bindet
/// fest `aufgaben:0.1.2` ein (passend zu arbeitsblatt 0.2.x); deren `loesung`
/// zeigt die Lösung sofort an - im Blatt stünden dann die Lösungen, ganz gleich,
/// welcher Lösungsmodus gesetzt ist.
///
/// ```typ
/// #teilaufgaben(columns: 2, tasks: ([$2 + 3$], [$5 times 7$]), loesungen: ([$5$], [$35$]))
/// ```
///
/// - tasks (array): Aufgaben. Kann leer sein, wenn ein Enum-Body übergeben wird.
/// - columns (auto, int): Anzahl der Spalten. Bei `auto` die Aufgabenanzahl.
/// - numbering (string): `"a)"` = echte Teilaufgaben; jedes andere Schema (z. B. `"i)"`) setzt
///   schlichte, so nummerierte Einträge, die den Teilaufgabenzähler nicht verändern.
/// - gutter (length): Abstände zwischen den Zellen.
/// - loesungen (array): Lösungen in derselben Reihenfolge wie die Aufgaben.
/// - ..args (arguments): Weitere benannte Argumente gehen an `table()`.
/// -> content
#let teilaufgaben(
  tasks: (),
  columns: auto,
  numbering: "a)",
  gutter: 1.25em,
  loesungen: (),
  ..args,
) = {
  tasks = if tasks.len() == 0 and args.pos().len() > 0 {
    args.pos().at(0).children.filter(it => it.func() == enum.item).map(it => it.body)
  } else { tasks }
  let spalten = if columns != auto { columns } else { tasks.len() }
  let zellen = ()
  for (key, task) in tasks.enumerate() {
    let loes = if loesungen.len() > key [#loesung[#loesungen.at(key)]]
    if numbering == "a)" {
      zellen.push(teilaufgabe()[#task #loes])
    } else {
      // Eigene Nummerierung (etwa "i)" für eine Liste innerhalb einer
      // Teilaufgabe): schlichte Einträge, die keine Teilaufgabe mitzählen.
      zellen.push(grid(columns: (auto, 1fr), column-gutter: 0.4em, std.numbering(numbering, key + 1), [#task #loes]))
    }
  }
  table(
    stroke: none,
    inset: 0mm,
    columns: (1fr,) * spalten,
    column-gutter: gutter,
    row-gutter: gutter,
    ..zellen,
    ..args.named(),
  )
}

/// Früherer Name von `teilaufgaben` (arbeitsblatt bis 0.2.x).
#let tasks = teilaufgaben

#let c_canvas = canvas
#let canvas(..args, body) = {
  c_canvas(
    ..args,
    {
      import draw: *
      set-style(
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

/// Fügt einen Seitenumbruch ein, der nur im Druckmodus wirkt.
///
/// Nützlich, um Seitenumbrüche gezielt nur für die gedruckte Version
/// einzufügen, ohne die Web-/Bildschirmansicht zu beeinflussen.
///
/// - loesungen-only (boolean): Wenn `true`, wirkt der Umbruch nur wenn `loesungen: "nur"` gesetzt ist. Default: `false`
/// ```typ
/// #print-pagebreak()
/// #print-pagebreak(loesungen-only: true)
/// ```
/// -> content
#let print-pagebreak(loesungen-only: false) = {
  context {
    let print = print-state.get()
    let loesungen = state("options", (:)).get().at("loesungen", default: "keine")
    let loesungen-aktiv = loesungen == "nur"
    if loesungen-only and not loesungen-aktiv { return }
    if print {
      pagebreak()
    }
  }
}

/// Fügt einen Seitenumbruch ein, der nur außerhalb des Druckmodus wirkt.
///
/// Nützlich, um Inhalte in der Web-/Bildschirmansicht zu trennen, ohne
/// den Druck-Seitenfluss zu stören.
///
/// - loesungen-only (boolean): Wenn `true`, wirkt der Umbruch nur wenn `loesungen: "nur"` gesetzt ist. Default: `false`
/// ```typ
/// #non-print-pagebreak()
/// #non-print-pagebreak(loesungen-only: true)
/// ```
/// -> content
#let non-print-pagebreak(loesungen-only: false) = {
  context {
    let print = print-state.get()
    let loesungen = state("options", (:)).get().at("loesungen", default: "keine")
    let loesungen-aktiv = loesungen == "nur"
    if loesungen-only and not loesungen-aktiv { return }
    if not print {
      pagebreak()
    }
  }
}

/// Mehrspalten-Layout-Helfer (Minipage).
///
/// Verteilt beliebig viele Inhaltsblöcke horizontal in Spalten. Spaltenbreiten
/// können explizit angegeben oder automatisch (gleichmäßig) berechnet werden.
///
/// ```typ
/// // Explizite Spaltenbreiten:
/// #minipage(columns: (1fr, 2fr), spacing: 1cm)[
///   Linke Spalte
/// ][
///   Rechte Spalte (doppelt so breit)
/// ]
///
/// // Automatische Gleichverteilung:
/// #minipage[Spalte 1][Spalte 2][Spalte 3]
/// ```
///
/// - columns (array, auto): Spaltenbreiten-Array (z. B. `(1fr, 2fr)`). `auto` → gleichmäßig.
/// - align (alignment): Vertikale Ausrichtung innerhalb der Spalten. Standard: `horizon`.
/// - spacing (length): Abstand zwischen den Spalten. Standard: `5mm`.
/// - ..args (any): Positionsargumente = Inhaltsblöcke; benannte Argumente an `table` weitergereicht.
/// -> content
#let minipage(columns: auto, align: horizon, spacing: 5mm, ..args) = {
  // Sammle alle Body-Argumente
  let bodies = args.pos()

  // Bestimme die Anzahl der Spalten automatisch, wenn nicht angegeben
  let effective-columns = if columns == auto {
    // Erstelle Array mit 1fr für jede übergebene Body
    (1fr,) * bodies.len()
  } else {
    columns
  }

  table(
    stroke: none,
    columns: effective-columns,
    align: align,
    inset: 0pt,
    column-gutter: spacing,
    ..args.named(),
    ..bodies,
  )
}

/// Erstellt einen anklickbaren Icon+Text-Hyperlink.
///
/// Kombiniert ein Icon (Emoji oder beliebigen Content) mit einem farbigen
/// Linknamen zu einem klickbaren Element.
///
/// ```typ
/// #icon-link("https://example.com", "Zur Website")
/// #icon-link("https://example.com", "GitHub", icon: "🐙", color: black)
/// ```
///
/// - url (string): Ziel-URL des Links.
/// - name (string): Angezeigter Linktext.
/// - icon (content): Icon vor dem Linktext. Standard: `emoji.chain` (🔗).
/// - color (color): Textfarbe des Linknamens. Standard: `blue`.
/// -> content
#let icon-link(url, name, icon: emoji.chain, color: blue) = {
  //fa-external-link(fill: blue)
  link(url)[#icon #text(fill: color, [#name])]
}

/// Erstellt eine QR-Code-Box mit Linktext.
///
/// Kombiniert einen QR-Code mit einem klickbaren `icon-link` in einer
/// `stickybox`. Die Schriftgröße des Links wird automatisch an die Boxbreite
/// angepasst.
///
/// ```typ
/// #qrbox("https://example.com", "Zur Website", width: 3cm)
/// ```
///
/// - url (string): URL für QR-Code und Hyperlink.
/// - name (string): Angezeigter Linktext unter dem QR-Code.
/// - width (length): Gesamtbreite der Box. Standard: `3cm`.
/// - ..args (any): Weitere benannte Argumente an `stickybox` weitergereicht.
/// -> content
#let qrbox(url, name, width: 3cm, ..args) = {
  stickybox(width: width, ..args)[
    #set align(center)
    #qr-code(url, width: 0.75 * width, light-color: white.transparentize(100%), quiet-zone: false, alt: "QR-Code")
    #align(
      center,
      layout(platz => {
        // Zielbreite: 80 % der Box, höchstens aber der Platz innerhalb des
        // Innenabstands der stickybox - sonst trennte der Linktext ("App-let").
        let ziel = calc.min(0.8 * width, platz.width)
        let mit-icon(s) = text(s, hyphenate: false, icon-link(url, name))
        let ohne-icon(s) = text(s, blue, hyphenate: false, link(url, name))
        let text-size = 12pt
        let content-link = mit-icon(text-size)
        let icon = true
        while measure(mit-icon(text-size)).width > ziel and text-size > 10pt {
          text-size = text-size - 0.1pt
          content-link = mit-icon(text-size)
        }
        if text-size <= 10pt {
          icon = false
          while measure(ohne-icon(text-size)).width < ziel and text-size < 12pt {
            text-size = text-size + 0.1pt
          }
          // Passt der Name auch ohne Icon nicht, bis 8 pt verkleinern; danach
          // bricht er an Leerzeichen oder Bindestrich um, getrennt wird nicht.
          while measure(ohne-icon(text-size)).width > ziel and text-size > 8pt {
            text-size = text-size - 0.1pt
          }
          content-link = ohne-icon(text-size)
        }
        text(
          size: text-size,
          [
            #v(-1em)
            #v(0.05 * width)
            #content-link
            #if icon { v(0.05 * width) }
          ],
        )
      }),
    )
  ]
}

/// Setzt Text in Monospace-Schrift (SF Mono).
///
/// Nützlich für Code-Snippets, Dateinamen oder andere technische Inhalte
/// im Fließtext.
///
/// ```typ
/// Öffne die Datei #mono[ab.typ] im Editor.
/// ```
///
/// - body (content): Inhalt, der in Monospace gesetzt wird.
/// -> content
#let mono(body) = text(font: "SF Mono", body)

/// Zeigt einen Arbeitsbereich für Schülerantworten (nur wenn `workspaces: true`).
///
/// Der Inhalt wird nur gerendert, wenn in `arbeitsblatt()` der Parameter
/// `workspaces: true` gesetzt ist. Damit kann derselbe Quelltext mit und
/// ohne Arbeitsbereiche kompiliert werden.
///
/// ```typ
/// #workspace(height: 5cm)[
///   #kariert(2)  // 2 mm-Karos als Zeichenfläche
/// ]
/// ```
///
/// - height (length): Standardhöhe des Arbeitsbereichs (wird an `body` übergeben). Standard: `5cm`.
/// - body (content): Inhalt des Arbeitsbereichs (z. B. kariertes Papier).
/// -> content
#let workspace(height: 5cm, body) = {
  context {
    let options = _state_options.get()
    if options.at("workspaces", default: false) {
      body
    }
  }
}

// ─── Themefähige Kästen ──────────────────────────────────────────────────────
//
// Dieselben Befehle wie in gentle-clues (`info`, `tip`, `memo`, …) mit
// denselben Argumenten. Ohne Theme (oder bei einem Theme ohne `kasten`)
// zeichnet weiterhin gentle-clues; sonst zeichnet das Theme.

#let _kasten-titel = (
  abstract: "Einführung", info: "Info", question: "Frage", memo: "Merke",
  task: "Aufgabe", conclusion: "Zusammenfassung", tip: "Tipp", success: "Erledigt",
  warning: "Achtung", error: "Fehler", example: "Beispiel", goal: "Ziel",
  idea: "Idee", experiment: "Experiment", notify: "Mitteilung", code: "Code",
  danger: "Gefahr",
)
#let _kasten-original = (
  abstract: _gc.abstract, info: _gc.info, question: _gc.question, memo: _gc.memo,
  task: _gc.task, conclusion: _gc.conclusion, tip: _gc.tip, success: _gc.success,
  warning: _gc.warning, error: _gc.error, example: _gc.example, goal: _gc.goal,
  idea: _gc.idea, experiment: _gc.experiment, notify: _gc.notify, code: _gc.code,
  danger: _gc.danger,
)
#let _kasten(art, ..args) = context {
  let th = _state_theme.get()
  let h = if type(th) == dictionary { th.at("kasten", default: none) } else { none }
  if h == none {
    (_kasten-original.at(art))(..args)
  } else {
    let n = args.named()
    let titel = n.at("title", default: _kasten-titel.at(art))
    h(
      art: art,
      titel: if n.at("headless", default: false) { none } else { titel },
      farbe: n.at("accent-color", default: auto),
      breakable: n.at("breakable", default: false),
      width: n.at("width", default: auto),
      args.pos().at(0, default: []),
    )
  }
}
#let abstract(..args) = _kasten("abstract", ..args)
#let info(..args) = _kasten("info", ..args)
#let question(..args) = _kasten("question", ..args)
#let memo(..args) = _kasten("memo", ..args)
#let conclusion(..args) = _kasten("conclusion", ..args)
#let tip(..args) = _kasten("tip", ..args)
#let success(..args) = _kasten("success", ..args)
#let warning(..args) = _kasten("warning", ..args)
#let error(..args) = _kasten("error", ..args)
#let example(..args) = _kasten("example", ..args)
#let goal(..args) = _kasten("goal", ..args)
#let idea(..args) = _kasten("idea", ..args)
#let experiment(..args) = _kasten("experiment", ..args)
#let notify(..args) = _kasten("notify", ..args)
#let danger(..args) = _kasten("danger", ..args)
