#import "@preview/fontawesome:0.6.0": *
#import "@preview/gentle-clues:1.2.0": *

// Titel ohne Aufzählung: `[2. Klassenarbeit]` ist für Typst eine Aufzählung mit
// einem Eintrag; im Titel ist die Zahl Text. Alles andere bleibt unverändert.
#let _titel-inline(titel) = {
  if type(titel) != content { return titel }
  let teile = if titel.has("children") { titel.children } else { (titel,) }
  let mit-zahl(teil) = teil.func() == enum.item and type(teil.at("number", default: auto)) == int
  if teile.filter(teil => teil.func() == enum.item).len() != 1 or not teile.any(mit-zahl) { return titel }
  teile.map(teil => if mit-zahl(teil) { [#str(teil.number). #teil.body] } else { teil }).join()
}

// States
#let _state_aufgaben = state("aufgaben", ())
#let _state_current_material_aufgabe = state("current_material_aufgabe", 0)
#let _state_current_material_index = state("current_material_index", 0)
#let _state_in_loesung = state("in_loesung", false)
#let _state_current_aufgabe_index = state("current_aufgabe_index", -1)
#let _state_loesungen_gezeigt = state("loesungen_gezeigt", 0)
// Ob gerade der Rumpf einer aufgabe() bzw. teilaufgabe() gesetzt wird - für
// loesung() an Stellen, an denen sonst keine Lösungsausgabe mehr folgt.
#let _state_in_aufgabe = state("in_aufgabe", false)
#let _state_in_teilaufgabe = state("in_teilaufgabe", false)
// Anzahl Materialien der Aufgabe vor der aktuellen Teilaufgabe (für
// Teilaufgaben nach dem Aufgabenrumpf, z. B. Shortcodes)
#let _state_ta_material_vorher = state("ta_material_vorher", 0)

// Theme-Hooks (seit 0.3.1). Ein Template wie `@schule/arbeitsblatt` legt hier
// ein Dictionary mit Darstellungsfunktionen ab. Fehlt ein Eintrag (oder ist
// gar kein Theme gesetzt), bleibt die bisherige Darstellung unverändert.
//   aufgabe(nummer:, titel:, icons:, punkte:, large:, number:)  Aufgabenkopf
//   teilaufgabe(label)                                          a), b), …
//   loesung(titel, body)                                        Lösungskasten
//   loesung-kopf(titel)                                         Lösungsblatt-Überschrift
//   material-kopf(titel)                                        „Material zu Aufgabe n“
#let _state_theme = state("ab-theme", none)
#let _theme-hook(name) = {
  let t = _state_theme.get()
  if type(t) == dictionary { t.at(name, default: none) } else { none }
}
// Mit Theme: kurze Aufgaben (unter 9 cm) nicht über den Seitenwechsel reißen.
#let _zusammen(inhalt, above: auto, below: auto) = block(above: above, below: below, width: 100%, layout(platz => {
  let h = measure(block(width: platz.width, inhalt)).height
  if h < 9cm { block(breakable: false, width: 100%, inhalt) } else { inhalt }
}))
#let _loesung-kasten(titel, body) = context {
  let h = _theme-hook("loesung")
  if h == none { goal(title: titel, accent-color: gray, breakable: true, body) } else { h(titel, body) }
}
#let _state_options = state(
  "options",
  (
    loesungen: "keine", //
    materialien: "seiten", // "keine", "sofort", "folgend", "seiten"
    workspaces: true,
    teilaufgabe-numbering: "a)",
    punkte: "aufgaben", // "keine", "aufgaben", "teilaufgaben", "alle", "keine-summe" oder Dictionary
    punkte-position: "ende", // "ende", "rand" (nur für Teilaufgaben relevant)
    punkte-template-aufgabe: punkte => [*#punkte BE*],
    punkte-template-teilaufgabe: punkte => [*[#punkte BE]*],
  ),
)

// Hilfsfunktion: Extrahiert punkte-anzeige aus opts.punkte (String oder Dictionary)
#let get-punkte-anzeige(opts) = {
  if type(opts.punkte) == dictionary {
    opts.punkte.at("anzeige", default: "aufgaben")
  } else {
    opts.punkte
  }
}

// Hilfsfunktion: Extrahiert punkte-position aus opts (aus Dictionary oder separat)
#let get-punkte-position(opts) = {
  if type(opts.punkte) == dictionary {
    opts.punkte.at("position", default: opts.at("punkte-position", default: "ende"))
  } else {
    opts.at("punkte-position", default: "ende")
  }
}
// BE runden: Summen aus Kommazahlen (0.1 + 0.2) auf zwei Stellen, ganze
// Zahlen als int.
#let _be-runden(p) = if type(p) == float {
  let r = calc.round(p, digits: 2)
  if calc.fract(r) == 0 { int(r) } else { r }
} else { p }

// BE für die Anzeige: gerundet und mit Dezimalkomma.
#let _be-anzeige(p) = {
  let r = _be-runden(p)
  if type(r) == float { str(r).replace(".", ",") } else { r }
}

// Formatierungsfunktion für BE-Anzeige
#let format-punkte(teil: false, points) = {
  let opts = _state_options.get()
  let tpl = if teil == true {
    opts.punkte-template-teilaufgabe
  } else {
    opts.punkte-template-aufgabe
  }
  // Call the template function with points
  tpl(_be-anzeige(points))
}

// Counter
#let _counter_aufgaben = counter("aufgaben")

// Ist der Inhalt höher als die Seite? (Bei automatischer Seitenhöhe nie.)
#let _ist-hoch(platz, inhalt) = {
  platz.height.pt() != float.inf and measure(block(width: platz.width, inhalt)).height > platz.height
}

// Rumpf einer umbrechbaren Abbildung: bricht nur um, wenn er höher ist als die
// Seite. In beiden Fällen derselbe Aufbau, sonst braucht Typst mehr Durchläufe.
#let _umbrechbar(inhalt) = layout(platz => block(breakable: _ist-hoch(platz, inhalt), inhalt))

// Schätzt aus den Seitenmaßen, ob der Inhalt länger ist als eine Seite.
#let _laenger-als-seite(inhalt) = {
  let (breite, hoehe) = (page.width, page.height)
  if breite == auto or hoehe == auto { return false }
  if page.flipped { (breite, hoehe) = (hoehe, breite) }
  measure(block(width: 0.76 * breite, inhalt)).height > 0.8 * hoehe
}

// Unsichtbar gesetzter Inhalt ("nur"): ohne Umbrüche, die sind dort verboten.
#let _ohne-umbruch(inhalt) = {
  show pagebreak: none
  show colbreak: none
  inhalt
}

// Kennt Typst die Stelle schon aus dem vorigen Durchlauf? Sonst liefern
// Zustände den Startwert oder den Endstand statt des Werts an dieser Stelle.
#let _stelle-bekannt() = query(selector(here())).len() > 0

// `true` erst hinter einer fertigen Aufgabe.
#let _state_nach_aufgabe = state("nach_aufgabe", false)
#let _ausserhalb() = _state_nach_aufgabe.get() and _stelle-bekannt()

// Options management
/// Aktualisiert die globalen Optionen des Pakets.
///
/// Einzelne oder mehrere Optionen können als Dictionary übergeben werden.
/// Bereits gesetzte Optionen bleiben erhalten.
///
/// ```typ
/// #set-options((loesungen: "sofort"))
/// #set-options((punkte: "alle", workspaces: false))
/// ```
///
/// - options (dictionary): Dictionary mit zu ändernden Optionspaaren
/// -> none
#let set-options(options) = {
  _state_options.update(curr => {
    curr + options
  })
}

/// Setzt alle Aufgaben-Zähler und -Zustände zurück.
///
/// Notwendig für den Bundle-Export (Typst 0.15+): Dort sind States und
/// Counter global über alle Dokumente des Bundles. Damit jede Variante
/// (Druck, Digital, Lösung) wieder bei Aufgabe 1 beginnt und sich die
/// registrierten Aufgaben/Lösungen/Erwartungen nicht über die Varianten
/// hinweg ansammeln, wird diese Funktion am Anfang jedes Varianten-Dokuments
/// aufgerufen. In Einzeldokumenten ist der Aufruf wirkungslos, aber harmlos.
///
/// ```typ
/// #reset-aufgaben()
/// ```
///
/// -> content
#let reset-aufgaben() = {
  // Marke VOR dem Zurücksetzen: Der Zustand an dieser Stelle ist der
  // Endstand des vorherigen Blocks (siehe `_aufgaben-final`).
  [#metadata("aufgaben-reset") <_aufgaben-reset>]
  _counter_aufgaben.update((0, 0))
  _state_nach_aufgabe.update(false)
  counter(figure.where(kind: "aufgabe")).update(0)
  counter(figure.where(kind: "teilaufgabe")).update(0)
  counter(figure.where(kind: "material")).update(0)
  counter(figure.where(kind: image)).update(0)
  counter(figure.where(kind: table)).update(0)
  _state_aufgaben.update(())
  _state_current_aufgabe_index.update(-1)
  _state_current_material_aufgabe.update(0)
  _state_current_material_index.update(0)
  _state_in_loesung.update(false)
  _state_loesungen_gezeigt.update(0)
}

#let show-loesung(aufg, teil: false) = {
  context {
    let opts = _state_options.get()

    if teil == false and aufg.loesung.len() > 0 {
      _state_in_loesung.update(true)
      _loesung-kasten(
        [Lösung #{ aufg.nummer } #if (aufg.title != none and aufg.title != []) [-- #{ aufg.title } ]],
        {
          // Main solutions
          aufg.loesung.filter(l => l.teil == 0).map(l => l.body).join(parbreak())

          // Sub-solutions
          if aufg.teile > 0 {
            let grouped = (:)
            for l in aufg.loesung.filter(l => l.teil > 0).sorted(key: l => l.teil) {
              let teil-key = str(l.teil)
              if teil-key not in grouped.keys() {
                grouped.insert(teil-key, ())
              }
              grouped.at(teil-key).push(l.body)
            }

            enum(
              numbering: if opts.teilaufgabe-numbering == "a)" { "a)" } else { n => numbering("1.1", aufg.nummer, n) },
              tight: false,
              ..grouped
                .pairs()
                .map(pair => {
                  let (teil, bodies) = pair
                  enum.item(int(teil), stack(spacing: 0.5em, ..bodies))
                }),
            )
          }
        },
      )
      _state_in_loesung.update(false)
    } else if aufg.loesung.filter(l => l.teil == teil).len() > 0 {
      _state_in_loesung.update(true)
      // Sub-solutions
      let loesung-bodies = aufg.loesung.filter(l => l.teil == teil).map(l => l.body)
      // teil == 0: Lösung zur ganzen Aufgabe; numbering("a)", 0) gäbe die
      // Warnung "latin cannot represent zero".
      let teil-label = if teil == 0 {
        none
      } else if opts.teilaufgabe-numbering == "a)" {
        numbering("a)", teil)
      } else {
        numbering("1.1", aufg.nummer, teil)
      }
      _loesung-kasten(
        [Lösung #if teil == 0 { { aufg.nummer } } else { teil-label }],
        // Eine einzelne Lösung ohne stack: so kann ein Theme die Bezeichnung
        // in dieselbe Zeile setzen.
        if loesung-bodies.len() == 1 { loesung-bodies.first() } else { stack(spacing: 0.5em, ..loesung-bodies) },
      )
      _state_in_loesung.update(false)
    }
  }
}

// Zeigt Lösungen inline (ohne Goalbox), formatiert wie Aufgaben
#let show-loesung-inline(aufg) = {
  context {
    let opts = _state_options.get()
    if aufg.loesung.len() == 0 { return }

    let kopf-hook = _theme-hook("loesung-kopf")
    let kopf-titel = [Lösung #{ aufg.nummer }#if aufg.title != none and aufg.title != [] [ -- #{ aufg.title }]]
    if kopf-hook != none {
      kopf-hook(kopf-titel)
    } else {
      block(
        width: 100%,
        above: 1.8em,
        below: 1em,
        spacing: 0pt,
        text(weight: "bold", size: 1.4em, [
          Lösung #{ aufg.nummer }
          #if aufg.title != none and aufg.title != [] [ $-$ #{ aufg.title }]
        ]),
      )
    }

    // Hauptlösung (teil == 0)
    aufg.loesung.filter(l => l.teil == 0).map(l => l.body).join(parbreak())

    // Teilaufgaben-Lösungen als Aufzählung
    if aufg.teile > 0 {
      let teil-loesungen = aufg.loesung.filter(l => l.teil > 0)
      if teil-loesungen.len() > 0 {
        let grouped = (:)
        for l in teil-loesungen.sorted(key: l => l.teil) {
          let teil-key = str(l.teil)
          if teil-key not in grouped.keys() {
            grouped.insert(teil-key, ())
          }
          grouped.at(teil-key).push(l.body)
        }
        enum(
          numbering: if opts.teilaufgabe-numbering == "a)" { "a)" } else { n => numbering("1.1", aufg.nummer, n) },
          tight: false,
          ..grouped
            .pairs()
            .map(pair => {
              let (teil, bodies) = pair
              enum.item(int(teil), stack(spacing: 0.5em, ..bodies))
            }),
        )
      }
    }
    v(1cm, weak: true)
  }
}

// Noch nicht angezeigte Lösungen ausgeben und als gezeigt merken.
#let _offene-loesungen() = {
  context {
    let alle = _state_aufgaben.get()
    let gezeigt = _state_loesungen_gezeigt.get()
    for i in range(gezeigt, alle.len()) {
      show-loesung-inline(alle.at(i))
    }
  }
  context _state_loesungen_gezeigt.update(_state_aufgaben.get().len())
}

// Im "nur"-Modus erscheinen die Lösungen einer Aufgabe beim Beginn der
// nächsten. Nach der letzten Aufgabe kommt keine mehr: dann erscheinen sie
// hier, außer es folgt noch eine Ausgabe (im Dokument oder aus der Vorlage).
#let _letzte-loesungen() = context {
  if _state_options.get().loesungen != "nur" { return }
  let alle = _state_aufgaben.get()
  if alle.len() == 0 or alle.last().loesung.len() == 0 { return }
  let grenze = query(selector(<_aufgaben-reset>).after(here()))
  let ende = if grenze.len() > 0 { _state_aufgaben.at(grenze.first().location()) } else { _state_aufgaben.final() }
  if ende.len() != alle.len() or ende.last().loesung.len() != alle.last().loesung.len() { return }
  let ausgabe = selector(<_loesungen-ausgabe>).after(here())
  if grenze.len() > 0 { ausgabe = ausgabe.before(grenze.first().location()) }
  if query(ausgabe).len() == 0 { _offene-loesungen() }
}

/// Gibt im Lösungsmodus `"nur"` alle noch nicht angezeigten Lösungen aus.
///
/// Idempotent: Jede Aufgabe wird höchstens einmal ausgegeben (verfolgt über
/// einen internen Zähler-State). Wird automatisch beim Beginn jeder neuen
/// Aufgabe sowie am Dokumentende aufgerufen; Templates wie `klassenarbeit`
/// können die Ausgabe damit auch früher anstoßen (z. B. vor dem
/// Erwartungshorizont).
///
/// -> content
#let show-offene-loesungen() = {
  [#metadata(none) <_loesungen-ausgabe>]
  _offene-loesungen()
}

/// Gibt Lösungen aus, die zuvor mit `loesung()` registriert wurden.
///
/// Wird automatisch aufgerufen, wenn `loesungen` auf `"folgend"`, `"seite"` oder
/// `"seiten"` gesetzt ist. Kann auch manuell aufgerufen werden.
///
/// - curr (boolean): Wenn `true`, wird nur die Lösung der zuletzt erstellten Aufgabe angezeigt. Default: `false`
/// - teil (boolean): Wenn eine Zahl, werden nur Lösungen der angegebenen Teilaufgabe angezeigt. Default: `false`
/// - inline (boolean): Wenn `true`, werden Lösungen ohne Goalbox direkt wie Aufgaben formatiert. Default: `false`
/// -> content
#let show-loesungen(curr: false, teil: false, inline: false) = {
  if curr == false and teil == false { [#metadata(none) <_loesungen-ausgabe>] }
  context if curr == false and teil == false and _state_options.get().loesungen == "nur" {
    // nur, was noch fehlt - sonst stünde es doppelt da
    _offene-loesungen()
  } else {
    let all = _state_aufgaben.get()
    if curr { all = if all.len() > 0 { (all.last(),) } else { () } } // ohne umgebende aufgabe(): nichts

    if not inline and _state_options.get().loesungen == "seite" {
      pagebreak(weak: true)
    }
    for aufg in all {
      if aufg.loesung.len() > 0 {
        if inline {
          show-loesung-inline(aufg)
        } else if _state_options.get().loesungen == "seiten" {
          page(show-loesung(aufg, teil: teil))
        } else if _state_options.get().loesungen in ("sofort", "folgend") {
          show-loesung(aufg, teil: teil)
        } else {
          show-loesung(aufg, teil: teil)
        }
      }
    }
  }
}

// Endstand der Aufgaben des aktuellen Blocks (bis zum nächsten
// `reset-aufgaben()`), statt des Endstands des ganzen Dokuments. Damit
// lesen mehrere Klassenarbeiten in einer Datei jeweils ihre eigenen BE.
// Muss in einem `context`-Block aufgerufen werden.
#let _aufgaben-final() = {
  let naechste = query(selector(<_aufgaben-reset>).after(here()))
  if naechste.len() > 0 {
    _state_aufgaben.at(naechste.first().location())
  } else {
    _state_aufgaben.final()
  }
}

// x-Position des rechten Textrands der aktuellen Seite (absolut), oder
// `none`, wenn sich der Seitenrand nicht bestimmen lässt.
// Berücksichtigt `inside`/`outside` (Bindung links: ungerade Seiten haben
// `outside` rechts). Muss in einem `context`-Block aufgerufen werden.
#let _rechter-textrand() = {
  let breite = page.width
  if type(breite) != length { return none }
  let m = page.margin
  let rechts = if type(m) == dictionary {
    if "right" in m { m.right }
    else if "outside" in m or "inside" in m {
      let ungerade = calc.odd(here().page())
      let links-bindung = page.binding == auto or page.binding == left
      if ungerade == links-bindung { m.at("outside", default: m.at("rest", default: none)) }
      else { m.at("inside", default: m.at("rest", default: none)) }
    } else { m.at("x", default: m.at("rest", default: none)) }
  } else { m }
  if type(rechts) == relative { rechts = rechts.length + rechts.ratio * breite }
  else if type(rechts) == ratio { rechts = rechts * breite }
  if type(rechts) != length { return none }
  breite - rechts
}

// Helper functions
/// Gibt die Gesamtpunktzahl einer Aufgabe oder Teilaufgabe zurück.
///
/// Muss in einem `context`-Block aufgerufen werden, da es auf den finalen
/// Dokumentzustand zugreift.
///
/// ```typ
/// #context [Aufgabe 1 hat #get-points(1) Punkte.]
/// #context [Teilaufgabe 2a hat #get-points(2, teil: 1) Punkte.]
/// ```
///
/// - aufg (integer): Aufgabennummer (1-basiert)
/// - teil (integer): Teilaufgabennummer (1-basiert); `none` für Gesamtpunkte der Aufgabe. Default: `none`
/// -> integer
#let get-points(aufg, teil: none, idx: none) = {
  let all = _aufgaben-final()
  let current = if idx != none {
    if idx < 0 or idx >= all.len() { return 0 }
    all.at(idx)
  } else {
    if aufg == none or aufg < 1 or aufg > all.len() { return 0 }
    all.at(aufg - 1)
  }
  if not "erwartungen" in current { return 0 }

  let erw = current.erwartungen
  if teil != none {
    erw = erw.filter(e => e.teil == teil)
  }

  return _be-runden(erw.fold(0, (sum, e) => sum + e.punkte))
}

// Tabellenzeilen des Erwartungshorizonts für eine Liste von Aufgaben.
// Liefert (rows, summe).
#let _erwartungen-zeilen(all, opts, grouped, erreicht) = {
  let rows = ()
  let gesamt-punkte = 0

  for aufg in all {
    if "erwartungen" in aufg and aufg.erwartungen.len() > 0 {
      // Hauptzeile für die Aufgabe
      let aufg-title = if aufg.title != none and aufg.title != [] {
        aufg.title
      } else {
        []
      }
      let aufg-punkte = aufg.erwartungen.fold(0, (sum, e) => sum + e.punkte)
      // Zur Gesamtsumme addieren
      gesamt-punkte += aufg-punkte

      // Prüfe ob Kompaktmodus (kein Titel und keine Teilaufgaben). Bei genau
      // einer Teilaufgabe braucht es die Kopfzeile, sonst fehlt die Nummer.
      let kompakt = aufg-title == [] and aufg.teile == 0

      // Nur Kopfzeile hinzufügen wenn NICHT im Kompaktmodus
      if not kompakt {
        // Dickere obere Linie für jede neue Aufgabe
        // Graue erste und letzte Spalte, weiße mittlere Spalte
        let stroke-aufg = (left: 0.5pt, right: 0.5pt, top: 1pt, bottom: 0.5pt)
        rows.push(table.cell(fill: gray.lighten(70%), stroke: stroke-aufg, strong[#aufg.nummer]))
        rows.push(table.cell(stroke: stroke-aufg, strong[#if aufg-title != [] [#aufg-title]]))
        rows.push(table.cell(fill: gray.lighten(70%), stroke: stroke-aufg, strong[#if erreicht {[#h(1em) / #_be-anzeige(aufg-punkte)]} else {[$#_be-anzeige(aufg-punkte)$]}]))
      }

      // Zeilen für Teilaufgaben/Erwartungen
      let grouped-erw = (:)
      for erw in aufg.erwartungen.sorted(key: e => e.teil) {
        let teil-key = str(erw.teil)
        if teil-key not in grouped-erw.keys() {
          grouped-erw.insert(teil-key, ())
        }
        grouped-erw.at(teil-key).push(erw)
      }

      for (teil-str, erwartungen) in grouped-erw.pairs().sorted(key: pair => int(pair.at(0))) {
        let teil = int(teil-str)
        let teil-label = if teil == 0 {
          // Im Kompaktmodus: Aufgabennummer statt leer
          if kompakt { strong[#aufg.nummer] } else { [] }
        } else if opts.teilaufgabe-numbering == "a)" {
          numbering("a)", teil)
        } else {
          numbering("1.1", aufg.nummer, teil)
        }

        if grouped {
          // Grouped: Eine Zeile pro Teilaufgabe mit allen Erwartungen zusammengefasst
          // Inhalte als Stack mit kleinem Abstand, damit ausreichend vertikaler Raum entsteht
          let inhalt = stack(spacing: 2 * 6pt, ..erwartungen.map(e => e.text))
          let punkte = erwartungen.fold(0, (sum, e) => sum + e.punkte)

          // Konsistente Zellformatierung wie im ungrouped-Zweig: überall table.cell verwenden
          // und ein einheitliches inset setzen, damit die Zeile nicht „zusammengedrückt" wirkt
          let inset = (y: 6pt)

          // Im Kompaktmodus (teil == 0): graue erste und letzte Spalte + dickere obere Linie
          if kompakt and teil == 0 {
            let stroke-top = (left: 0.5pt, right: 0.5pt, top: 1pt, bottom: 0.5pt)
            rows.push(table.cell(align: top, inset: inset, stroke: stroke-top, fill: gray.lighten(70%), teil-label))
            rows.push(table.cell(align: left, inset: inset, stroke: stroke-top, inhalt))
            rows.push(table.cell(align: center, inset: inset, stroke: stroke-top, fill: gray.lighten(70%), strong[#if erreicht {[#h(1em) / #_be-anzeige(punkte)]} else {[$#_be-anzeige(punkte)$]}]))
          } else {
            rows.push(table.cell(align: top, inset: inset, teil-label))
            rows.push(table.cell(align: left, inset: inset, inhalt))
            rows.push(table.cell(align: center, inset: inset, if erreicht {[#h(1em) / #_be-anzeige(punkte)]} else {[$#_be-anzeige(punkte)$]}))
          }
        } else {
          // Ungrouped: Eine Zeile pro Erwartung
          for (idx, erw) in erwartungen.enumerate() {
            let show-label = if idx == 0 { teil-label } else { [] }

            // Basis-Stroke
            let stroke-override = if idx == 0 {
              (left: 0.5pt, right: 0.5pt, top: 0.5pt, bottom: none)
            } else if idx < erwartungen.len() - 1 {
              // Keine untere Linie zwischen Erwartungen derselben Teilaufgabe
              (left: 0.5pt, right: 0.5pt, top: none, bottom: none)
            } else if idx == erwartungen.len() - 1 {
              // Keine untere Linie zwischen Erwartungen derselben Teilaufgabe
              (left: 0.5pt, right: 0.5pt, top: none, bottom: 0.5pt)
            } else {
              0.5pt
            }

            // Einheitlicher, etwas größerer vertikaler Innenabstand für alle Zeilen
            let inset = (y: 6pt)

            // Im Kompaktmodus (teil == 0 und erste Erwartung): dickere obere Linie + graue erste/letzte Spalte
            if kompakt and teil == 0 and idx == 0 {
              stroke-override = (left: 0.5pt, right: 0.5pt, top: 1pt, bottom: none)
              rows.push(table.cell(align: top, stroke: stroke-override, inset: inset, fill: gray.lighten(70%), show-label))
              rows.push(table.cell(align: top + left, stroke: stroke-override, inset: inset, erw.text))
              rows.push(table.cell(align: top + center, stroke: stroke-override, inset: inset, fill: gray.lighten(70%), strong[#if erreicht {[#h(1em) / #_be-anzeige(erw.punkte)]} else {[$#_be-anzeige(erw.punkte)$]}]))
            } else if kompakt and teil == 0 {
              // Weitere Erwartungen im Kompaktmodus: nur graue Spalten
              rows.push(table.cell(align: top, stroke: stroke-override, inset: inset, fill: gray.lighten(70%), show-label))
              rows.push(table.cell(align: top + left, stroke: stroke-override, inset: inset, erw.text))
              rows.push(table.cell(align: top + center, stroke: stroke-override, inset: inset, fill: gray.lighten(70%), strong[#if erreicht {[#h(1em) / #_be-anzeige(erw.punkte)]} else {[$#_be-anzeige(erw.punkte)$]}]))
            } else {
              // Normal: keine besonderen Formatierungen
              rows.push(table.cell(align: top, stroke: stroke-override, inset: inset, show-label))
              rows.push(table.cell(align: top + left, stroke: stroke-override, inset: inset, erw.text))
              rows.push(table.cell(align: top + center, stroke: stroke-override, inset: inset, if erreicht {[#h(1em) / #_be-anzeige(erw.punkte)]} else {[$#_be-anzeige(erw.punkte)$]}))
            }
          }
        }
      }
    }
  }

  (rows, gesamt-punkte)
}

/// Zeigt den Erwartungshorizont als formatierte Tabelle an.
///
/// Listet alle Erwartungen mit Teilaufgabenzuordnung und Punktzahlen auf.
/// Am Ende wird eine Zeile mit der Gesamtpunktzahl angezeigt.
///
/// Mit `alle: true` entsteht ein gemeinsamer Erwartungshorizont über alle
/// Blöcke des Dokuments (z. B. Teil A und Teil B als zwei `klassenarbeit()`
/// in einer Datei): je Block eine Zwischenüberschrift und Zwischensumme,
/// am Ende die Gesamtsumme. Dafür in den Blöcken `erwartungen: false` setzen
/// und `show-erwartungen(alle: true)` einmal ans Dokumentende stellen.
///
/// ```typ
/// #show-erwartungen(alle: true, teile: ([Teil A -- ohne Hilfsmittel], [Teil B -- mit Hilfsmitteln]))
/// ```
///
/// - grouped (boolean): Wenn `true`, werden alle Erwartungen einer Teilaufgabe in einer Zeile zusammengefasst. Default: `false`
/// - new-page (boolean): Wenn `true`, wird der Erwartungshorizont auf einer neuen Seite gestartet. Default: `false`
/// - erreicht (boolean): Wenn `true`, wird `__ / X` statt `X` angezeigt (für eintragbare Punktzahlen). Default: `false`
/// - alle (boolean): Wenn `true`, werden alle Blöcke des Dokuments zusammengefasst. Default: `false`
/// - teile (array): Überschriften der Blöcke für `alle: true`; fehlende werden als „Teil A“, „Teil B“, … ergänzt. Default: `()`
/// -> content
#let show-erwartungen(grouped: false, new-page: false, erreicht: false, alle: false, teile: ()) = {
  context {
    let opts = _state_options.get()
    let rows = ()
    let gesamt-punkte = 0
    let stroke-summe = (left: 0.5pt, right: 0.5pt, top: 1pt, bottom: 0.5pt)
    let _summe(p) = if erreicht {[#h(1em) / #_be-anzeige(p)]} else {[#_be-anzeige(p)]}

    if alle {
      // Endstand jedes Blocks: an jeder Reset-Marke steht der Stand des
      // vorherigen Blocks, am Dokumentende der des letzten.
      let bloecke = query(<_aufgaben-reset>).map(m => _state_aufgaben.at(m.location()))
      bloecke.push(_state_aufgaben.final())
      bloecke = bloecke.filter(b => b.any(a => "erwartungen" in a and a.erwartungen.len() > 0))
      for (i, block-aufgaben) in bloecke.enumerate() {
        let (block-rows, block-summe) = _erwartungen-zeilen(block-aufgaben, opts, grouped, erreicht)
        let titel = teile.at(i, default: [Teil #numbering("A", i + 1)])
        rows.push(table.cell(colspan: 3, fill: gray.lighten(40%), stroke: stroke-summe, align: left, strong(titel)))
        rows += block-rows
        rows.push(table.cell(fill: gray.lighten(70%), stroke: stroke-summe, strong[$Sigma$]))
        rows.push(table.cell(stroke: stroke-summe, strong[Summe #titel]))
        rows.push(table.cell(fill: gray.lighten(70%), stroke: stroke-summe, strong(_summe(block-summe))))
        gesamt-punkte += block-summe
      }
    } else {
      (rows, gesamt-punkte) = _erwartungen-zeilen(_aufgaben-final(), opts, grouped, erreicht)
    }

    // Schlusszeile mit Gesamtsumme der Punkte hinzufügen (nur wenn es überhaupt Zeilen gibt)
    if rows.len() > 0 {
      let stroke-gesamt = if alle { (left: 0.5pt, right: 0.5pt, top: 2pt, bottom: 0.5pt) } else { stroke-summe }
      rows.push(table.cell(fill: gray.lighten(70%), stroke: stroke-gesamt, strong[$Sigma$]))
      rows.push(table.cell(stroke: stroke-gesamt, strong(if alle [Gesamtsumme] else [Summe])))
      rows.push(table.cell(fill: gray.lighten(70%), stroke: stroke-gesamt, strong(_summe(gesamt-punkte))))
    }
    if rows.len() > 0 {
      let element = if new-page { page } else { block }
      element[
        #block(text(size: 1.25em, weight: "bold")[Erwartungshorizont])
        #table(
          columns: (auto, 1fr, auto),
          align: (center + horizon, left + horizon, center + horizon),
          inset: 8pt,
          stroke: 0.5pt,
          table.header(strong[Nr.], strong[Inhalt], strong[BE]),
          ..rows,
        )
      ]
    }
  }
}

/// Zeigt eine Bewertungstabelle mit Aufgaben- und Teilaufgabenspalten an.
///
/// Das erste Positionsargument steuert die Anzeige der möglichen Punkte:
/// `true` = mit möglichen Punkten (Standard), `false` = leere Felder, `none` = nur erreichte-Punkte-Zeile.
///
/// - ..args (any): Optionales erstes Positionsargument: `true`, `false` oder `none` für Punkte-Anzeige
/// - compact (boolean): Kompaktere Darstellung mit kleinerem Text und schmaleren Zeilen. Default: `false`
/// - full (boolean): Zeigt zusätzliche Gesamtspalte pro Aufgabe bei Aufgaben mit Teilaufgaben. Default: `false`
/// -> content
#let show-bewertung(..args, compact: false, full: false) = {
  let pos-args = args.pos()
  let punkte = true
  if pos-args.len() == 1 {
    punkte = pos-args.at(0)
  }
  context {
    let all = _aufgaben-final()
    let opts = _state_options.get()

    if all.len() == 0 { return }

    // Konfiguration
    let thick-stroke = 1pt  // Dicker Strich zwischen Spaltengruppen
    
    // Erstelle Header-Zeilen und Spalten
    let text-size = if compact { 0.9em } else { 1em }
    let row-height = if compact { 0.9cm } else { 1cm }
    let header-row1 = (table.cell(rowspan: 2, fill: gray.lighten(70%), text(if compact { 0.8 * text-size } else { text-size }, strong[Aufgabe])),)
    let header-row2 = ()
    let columns = (auto,)

    // Zeile für "mögliche Punkte"
    let moegliche-punkte-row = (table.cell(fill: gray.lighten(70%), text(if compact { 0.65em } else { 0.9em }, strong(if compact { "mögl. \nPunkte" } else { "mögliche Punkte" }))),)
    // Zeile für "erreichte Punkte"
    let erreichte-punkte-row = (table.cell(fill: gray.lighten(70%), text(if compact { 0.65em } else { 0.9em }, strong(if compact { "Punkte" } else { "erreichte Punkte" }))),)

    let gesamt-punkte = 0
    let cell-width = auto

    for aufg in all {
      let aufg-punkte = if "erwartungen" in aufg { aufg.erwartungen.fold(0, (sum, e) => sum + e.punkte) } else { 0 }
      gesamt-punkte += aufg-punkte

      // Gruppiere Erwartungen nach Teilaufgaben
      let grouped-erw = (:)
      if "erwartungen" in aufg {
        for erw in aufg.erwartungen.sorted(key: e => e.teil) {
          let teil-key = str(erw.teil)
          if teil-key not in grouped-erw.keys() {
            grouped-erw.insert(teil-key, ())
          }
          grouped-erw.at(teil-key).push(erw)
        }
      }

      // Prüfe, ob es echte Teilaufgaben gibt (basierend auf aufg.teile)
      // Zusätzliche Absicherung: Prüfe, ob es tatsächlich Erwartungen mit teil > 0 gibt
      // (behebt Timing-Problem bei der letzten Aufgabe)
      let hat-teilaufgaben = aufg.teile > 0 and aufg.teile != none
      if hat-teilaufgaben and grouped-erw.keys().filter(k => k != "0").len() == 0 {
        hat-teilaufgaben = false
      }

      // Wenn keine Teilaufgaben vorhanden: Erstelle trotzdem eine Spalte für die Hauptaufgabe
      if not hat-teilaufgaben {
        let left-stroke = thick-stroke
        header-row1.push(table.cell(rowspan: 2, stroke: (left: left-stroke), fill: if full { gray.lighten(70%) } else { white }, inset: (x: 12pt, y: 8pt), text(text-size, strong[#aufg.nummer])))

        // Hole Punkte für die Hauptaufgabe (teil == 0)
        let teil-punkte = if "0" in grouped-erw.keys() {
          grouped-erw.at("0").fold(0, (sum, e) => sum + e.punkte)
        } else {
          0
        }

        // punkte: true => zeige Punkte, false => zeige leer, none => überspringe Zeile
        if punkte == true and teil-punkte > 0 {
          moegliche-punkte-row.push(table.cell(stroke: (left: left-stroke), fill: if full { gray.lighten(70%) } else { white }, text(text-size, if full { strong[#_be-anzeige(teil-punkte)] } else { [#_be-anzeige(teil-punkte)] })))
        } else if punkte == false {
          moegliche-punkte-row.push(table.cell(stroke: (left: left-stroke), fill: if full { gray.lighten(70%) } else { white }, []))
        } else if punkte == true {
          moegliche-punkte-row.push(table.cell(stroke: (left: left-stroke), fill: if full { gray.lighten(70%) } else { white }, []))
        }
        erreichte-punkte-row.push(table.cell(stroke: (left: left-stroke), fill: if full { gray.lighten(70%) } else { white }, []))
        columns.push(cell-width)
        continue
      } else {
        // Hat Teilaufgaben: Erstelle Spalten für alle Teilaufgaben (1 bis aufg.teile)
        // BE direkt an der Aufgabe (teil == 0) bekommen eine eigene Spalte „–“,
        // damit die Spalten die Summe ergeben.
        let teil0-punkte = if "0" in grouped-erw.keys() {
          grouped-erw.at("0").fold(0, (sum, e) => sum + e.punkte)
        } else { 0 }
        let teil0-spalte = teil0-punkte > 0
        let colspan-value = aufg.teile + (if full { 1 } else { 0 }) + (if teil0-spalte { 1 } else { 0 })
        let left-stroke = thick-stroke
        header-row1.push(table.cell(stroke: (bottom: none, left: left-stroke), fill: if full { gray.lighten(70%) } else { white }, colspan: colspan-value, text(text-size, strong[#aufg.nummer])))

        // Wenn full: true, füge Gesamtpunkte-Spalte vor den Teilaufgaben ein
        if full {
          header-row2.push(table.cell(stroke: (top: none, left: left-stroke), fill: gray.lighten(70%), text(text-size, [])))
          if punkte == true {
            moegliche-punkte-row.push(table.cell(stroke: (left: left-stroke), fill: gray.lighten(70%), text(text-size, strong[$#_be-anzeige(aufg-punkte)$])))
          } else if punkte == false {
            moegliche-punkte-row.push(table.cell(stroke: (left: left-stroke), fill: gray.lighten(70%), []))
          } else if punkte == true {
            moegliche-punkte-row.push(table.cell(stroke: (left: left-stroke), fill: gray.lighten(70%), []))
          }
          erreichte-punkte-row.push(table.cell(stroke: (left: left-stroke), fill: gray.lighten(70%), []))
          columns.push(cell-width)
        }

        if teil0-spalte {
          let s0 = if full { 0.5pt } else { left-stroke }
          header-row2.push(table.cell(stroke: (left: s0), text(text-size, strong[–])))
          if punkte == true {
            moegliche-punkte-row.push(table.cell(stroke: (left: s0), text(text-size, [$#_be-anzeige(teil0-punkte)$])))
          } else if punkte == false {
            moegliche-punkte-row.push(table.cell(stroke: (left: s0), []))
          }
          erreichte-punkte-row.push(table.cell(stroke: (left: s0), []))
          columns.push(cell-width)
        }

        // Iteriere über ALLE Teilaufgaben (nicht nur die mit Erwartungen)
        for teil-nr in range(1, aufg.teile + 1) {
          let teil-key = str(teil-nr)
          let teil-label = if opts.teilaufgabe-numbering == "a)" {
            numbering("a)", teil-nr)
          } else {
            numbering("1.1", aufg.nummer, teil-nr)
          }

          // Hole Punkte für diese Teilaufgabe (falls Erwartungen vorhanden)
          let teil-punkte = if teil-key in grouped-erw.keys() {
            grouped-erw.at(teil-key).fold(0, (sum, e) => sum + e.punkte)
          } else {
            0
          }

          // Setze linken Strich für die erste Teilaufgabe
          // Bei full: true nur normaler Strich (weil schon die Summen-Spalte den dicken Strich hat)
          let teil-left-stroke = if teil-nr == 1 and not full and not teil0-spalte { left-stroke } else { 0.5pt }
          header-row2.push(table.cell(stroke: (left: teil-left-stroke), text(text-size, strong[#teil-label])))
          // punkte: true => zeige Punkte, false => zeige leer, none => überspringe Zeile
          if punkte == true and teil-punkte > 0 {
            moegliche-punkte-row.push(table.cell(stroke: (left: teil-left-stroke), text(text-size, [$#_be-anzeige(teil-punkte)$])))
          } else if punkte == false {
            moegliche-punkte-row.push(table.cell(stroke: (left: teil-left-stroke), []))
          } else if punkte == true {
            moegliche-punkte-row.push(table.cell(stroke: (left: teil-left-stroke), []))
          }
          erreichte-punkte-row.push(table.cell(stroke: (left: teil-left-stroke), []))
          columns.push(cell-width)
        }
      }
    }

    // Summen-Spalte
    header-row1.push(table.cell(rowspan: 2, stroke: (left: thick-stroke), fill: gray.lighten(70%), text(text-size, strong[$Sigma$])))
    columns.push(if cell-width == auto { auto } else { 1.25 * cell-width })
    // punkte: true => zeige Gesamtpunkte, false => zeige leer, none => überspringe Zeile
    if punkte == true {
      moegliche-punkte-row.push(table.cell(stroke: (left: thick-stroke), fill: gray.lighten(70%), text(text-size, strong[#if gesamt-punkte > 0 [#_be-anzeige(gesamt-punkte)]])))
    } else if punkte == false {
      moegliche-punkte-row.push(table.cell(stroke: (left: thick-stroke), fill: gray.lighten(70%), []))
    }
    erreichte-punkte-row.push(table.cell(stroke: (left: thick-stroke), fill: gray.lighten(70%), []))

    // Erstelle Tabelle mit oder ohne "mögliche Punkte" Zeile
    let table-inset = if compact { 5pt } else { 8pt }
    if punkte != none {
      table(
        columns: columns,
        rows: (auto, auto, row-height, row-height),
        align: center + horizon,
        inset: table-inset,
        stroke: 0.5pt,
        ..header-row1,
        ..header-row2,
        ..moegliche-punkte-row,
        ..erreichte-punkte-row,
      )
    } else {
      table(
        columns: columns,
        rows: (auto, auto, row-height, row-height),
        align: center + horizon,
        inset: table-inset,
        stroke: 0.5pt,
        ..header-row1,
        ..header-row2,
        ..erreichte-punkte-row,
      )
    }
  }
}

// Material system
#let show-material(aufg, start: 0) = {
  if aufg.materialien.len() > 0 {
    // Set current aufgabe for material numbering
    _state_current_material_aufgabe.update(aufg.nummer)
    context {
      let h = _theme-hook("material-kopf")
      if h != none { h[Material zu Aufgabe #aufg.nummer] } else {
        block(width: 100%, below: 1em, above: 1.5em, text(14pt, weight: "bold")[Material zu Aufgabe #aufg.nummer]) // Materialüberschrift
      }
    }
    for (index, m) in aufg.materialien.enumerate() {
      // Set current material index (1-based)
      _state_current_material_index.update(start + index + 1)
      m.body
    }
  }
}

/// Gibt Materialien aus, die zuvor mit `material()` registriert wurden.
///
/// Wird automatisch aufgerufen, wenn `materialien` auf `"sofort"` oder `"seiten"` gesetzt ist.
/// Kann auch manuell aufgerufen werden.
///
/// - curr (boolean): Wenn `true`, wird nur das Material der zuletzt erstellten Aufgabe angezeigt. Default: `false`
/// -> content
#let show-materialien(curr: false) = {
  context {
    let all = _state_aufgaben.get()
    if curr { all = if all.len() > 0 { (all.last(),) } else { () } } // ohne umgebende aufgabe(): nichts
    if _state_options.get().materialien == "seite" {
      pagebreak(weak: true)
    }
    for aufg in all {
      if aufg.materialien.len() > 0 {
        if _state_options.get().materialien == "seiten" {
          page(show-material(aufg))
        } else {
          show-material(aufg)
        }
      }
    }
  }
}

/// Registriert ein Material und ordnet es der aktuellen Aufgabe zu.
///
/// Materialien werden automatisch mit M{Nr}-{Buchstabe} beschriftet (z. B. M1-A).
/// Der Anzeigemodus wird über `set-options((materialien: ...))` gesteuert.
///
/// - body (content): Inhalt des Materials
/// - caption (content): Beschriftung des Materials. Default: `none`
/// - label (label): Label zur Referenzierung mit `@`. Default: `none`
/// -> none
#let material(body, caption: none, label: none) = {
  let mat = [
    // Bricht nur um, wenn es höher ist als die Seite; `sticky` hält Inhalt und
    // Beschriftung zusammen.
    #show figure.where(kind: "material"): set block(breakable: true)
    #figure(
      context {
        set block(sticky: not _laenger-als-seite(body))
        align(left, _umbrechbar({
          set block(sticky: false)
          body
        }))
      },
      caption: caption,
      kind: "material",
      supplement: none,
    ) #if label != none { if type(label) == std.label { label } else { std.label(label) } }
    #v(-0.5em)
    #line(length: 100%, stroke: 0.5pt)
  ]
  context {
    // Hinter der Aufgabe ist deren Material schon ausgegeben: hier zeigen.
    let opts = _state_options.get()
    let alle = _state_aufgaben.get()
    if opts.materialien in ("sofort", "seiten", "folgend") and opts.loesungen != "nur" and _stelle-bekannt() {
      if alle.len() == 0 {
        mat
      } else if _ausserhalb() and not _state_in_teilaufgabe.get() {
        let aufg = alle.last()
        // Spalten- statt Seitenumbruch: wirkt im Seitenfluss gleich, bricht
        // aber in einem Kasten nicht ab.
        if opts.materialien == "seiten" { colbreak(weak: true) }
        show-material((..aufg, materialien: ((body: mat),)), start: aufg.materialien.len())
      }
    }
    _state_aufgaben.update(all => {
      if all.len() > 0 {
        all
          .at(-1)
          .materialien
          .push((
            body: mat,
          ))
      }
      all
    })
  }
}

/// Ist der Arbeitsbereich ein flexibles Feld (`kariert(rows: 1fr)` o. Ä., ein
/// Block mit Bruchteilhöhe)? Solche Felder setzt `teilaufgabe` nicht in die
/// Abbildung, sondern dahinter in den Textfluss - nur dort teilen sie sich den
/// freien Platz der Seite.
#let _ist-flex-workspace(ws) = (
  type(ws) == content and ws.func() == block and type(ws.at("height", default: auto)) == fraction
)

/// Seiten mit automatischer Höhe (Digitalfassung) haben keinen freien Platz
/// zum Teilen: Dort bekommt ein flexibles Feld 3 cm je `fr` (braucht context).
#let _flex-fest(ws) = block(height: ws.height / 1fr * 3cm, width: 100%, ws)

// Main components
/// Erstellt eine nummerierte Aufgabe.
///
/// Die Aufgabe erhält automatisch eine fortlaufende Nummer. Als Positionsargumente
/// werden entweder nur der Rumpf (`body`) oder erst Titel dann Rumpf erwartet.
///
/// ```typ
/// #aufgabe[Berechne die Summe von 15 und 27.]
/// #aufgabe[Mein Titel][Aufgabentext hier]
/// #aufgabe(title: "Addition")[Berechne ...]
/// ```
///
/// - title (content): Titel der Aufgabe. Default: `none`
/// - method (string): Sozialform: `"EA"` (Einzelarbeit), `"PA"` (Partnerarbeit), `"GA"` (Gruppenarbeit). Default: `""`
/// - icons (array): Array mit zusätzlichen Icons (z. B. `(emoji.lightbulb,)`). Default: `()`
/// - large (boolean): Größere Überschrift (1.4em statt 1.2em). Default: `true`
/// - number (boolean): Aufgabennummer anzeigen. Default: `true`
/// - workspace (content): Optionaler Arbeitsbereich für Schülerantworten (z. B. `v(3cm)`). Default: `none`
/// - label (label): Label zur Referenzierung mit `@`. Default: `none`
/// - ..args (content): Pflicht-Positionsargumente: entweder `body` oder `title, body`
/// -> content
#let aufgabe(
  title: none,
  method: "",
  icons: (),
  large: true,
  number: true,
  workspace: none,
  label: none,
  ..args,
) = {
  // Parse positional arguments
  let pos-args = args.pos()
  let body = none
  let actual-title = title

  if pos-args.len() == 1 {
    // Single argument: body
    body = pos-args.at(0)
  } else if pos-args.len() == 2 {
    // Two arguments: title, body
    actual-title = pos-args.at(0)
    body = pos-args.at(1)
  } else {
    panic("aufgabe expects 1 or 2 positional arguments")
  }
  actual-title = _titel-inline(actual-title)

  // "nur"-Modus: Lösungen der VORHERIGEN Aufgaben anzeigen, bevor die neue
  // beginnt. So sind auch Lösungen erfasst, die nach dem aufgabe()-Aufruf
  // registriert wurden (z. B. von Shortcode-Teilaufgaben außerhalb des
  // Bodys). Die letzte Aufgabe wird vom Template am Dokumentende ausgegeben.
  context if _state_options.get().loesungen == "nur" {
    _offene-loesungen()
  }

  _counter_aufgaben.step()
  _counter_aufgaben.update(n => (n, 0)) // Reset sublevel to 0
  counter(figure.where(kind: "teilaufgabe")).update(0)

  // Icon handling
  let ic = ()
  if method == "EA" { ic.push(fa-user-large()) }
  if method == "PA" { ic.push(fa-user-group()) }
  if method == "GA" { ic.push(fa-users()) }
  ic += icons

  // Update state
  context {
    let ct_aufgaben = _counter_aufgaben.get().at(0)
    _state_aufgaben.update(all => {
      all.push((
        nummer: ct_aufgaben,
        title: actual-title,
        teile: 0,
        loesung: (),
        materialien: (),
        erwartungen: (),
      ))
      all
    })
    _state_current_aufgabe_index.update(i => i + 1)
  }
  _state_in_aufgabe.update(true)
  _state_nach_aufgabe.update(false)

  // Hängende Marke: Ein Theme mit `marke` setzt bei Aufgaben ohne Titel die
  // Nummer neben die erste Textzeile statt in eine eigene Kopfzeile.
  let haengend() = {
    _theme-hook("marke") != none and (actual-title == none or actual-title == []) and number and label == none
  }
  if (actual-title != none and actual-title != []) or number {
    context {
      if _state_options.get().loesungen == "nur" {
        // Unsichtbarer Anker, damit `@label`-Verweise (z. B. in Lösungen)
        // auch im Lösungsdokument funktionieren und der Zähler weiterläuft.
        let anker = figure(kind: "aufgabe", supplement: none, [])
        if label != none {
          place(hide[#anker #if type(label) == std.label { label } else { std.label(label) }])
        } else {
          place(hide(anker))
        }
        return
      }
      if haengend() {
        // Zähler wie bei der Kopf-Figure weiterschalten (Teilaufgaben-Refs „1.1“)
        counter(figure.where(kind: "aufgabe")).step()
        return
      }
      let theme-kopf = _theme-hook("aufgabe")
      let auf-head = figure(
        kind: "aufgabe",
        supplement: none,
        gap: 0pt,
        if theme-kopf != none {
          let opts = _state_options.get()
          let points = if get-punkte-anzeige(opts) in ("aufgaben", "alle") {
            get-points(none, idx: _state_current_aufgabe_index.get())
          } else { 0 }
          align(left, theme-kopf(
            nummer: _counter_aufgaben.get().first(),
            titel: if actual-title == [] { none } else { actual-title },
            icons: ic,
            punkte: if points > 0 { format-punkte(teil: false, points) } else { none },
            large: large,
            number: number,
          ))
        } else { text(
          weight: "bold",
          size: if large { 1.4em } else { 1.2em },
          [
            #let nums = _counter_aufgaben.get()
            #if ic.len() > 0 { ic.join() }
            #if number { "Aufgabe " + str(nums.first()) }
            #if number and (actual-title != none and actual-title != []) [ $-$ ]
            #if actual-title != none [#actual-title]
            #h(1fr)
            #let opts = _state_options.get()
            #if get-punkte-anzeige(opts) in ("aufgaben", "alle") {
              let points = get-points(none, idx: _state_current_aufgabe_index.get())
              if points > 0 {
                format-punkte(teil: false, points)
              }
            }
          ],
        ) },
      )
      if label != none [
        #block(
          width: 100%,
          above: 1.8em,
          below: 1em,
          spacing: 0pt,
          // Mit Theme: Kopf nie allein am Seitenende
          sticky: theme-kopf != none,
          [
            #auf-head
            #if type(label) == std.label { label } else { std.label(label) }
          ],
        )
      ] else [
        #block(
          width: 100%,
          above: 1.8em,
          below: 1em,
          spacing: 0pt,
          // Mit Theme: Kopf nie allein am Seitenende
          sticky: theme-kopf != none,
          auf-head,
        )
      ]
    }
  }
  // Content - nur wenn body nicht leer ist
  // Im "nur"-Modus: body unsichtbar layouten, damit loesung()/erwartung() registriert werden
  context {
    if _state_options.get().loesungen == "nur" {
      if body != none and body != [] { place(hide(_ohne-umbruch(body))) }
    } else if haengend() {
      let t = _state_theme.get()
      let breite = t.at("marke-breite", default: 2.2em)
      // block mit inset statt pad: pad wäre nur so breit wie sein Inhalt,
      // zentrierte Tabellen säßen dann zu weit links.
      _zusammen(above: 1.8em, below: 1em, block(width: 100%, inset: (left: breite), {
        place(top + left, dx: -breite, (t.marke)(_counter_aufgaben.get().first()))
        if body != none { body }
      }))
    } else if body != none and body != [] {
      if _state_theme.get() != none { _zusammen(above: 1em, block(width: 100%, body)) } else { body }
    }
  }
  // Workspace
  context if workspace != none and _state_options.get().workspaces and _state_options.get().loesungen != "nur" {
    if not _ist-flex-workspace(workspace) {
      block(width: 100%, inset: (x: 0em, y: 0.5em))[#workspace]
    } else if page.height == auto {
      block(width: 100%, inset: (x: 0em, y: 0.5em), _flex-fest(workspace))
    } else {
      // im Textfluss, damit es sich den freien Platz mit anderen teilt
      block(height: workspace.height, width: 100%, above: 0.5em, below: 0.5em, workspace)
    }
  }
  // "sofort" materials
  // Ist die Stelle noch nicht bekannt, gehört das Material vielleicht zu einer
  // anderen Aufgabe; in einem Kasten bräche der Umbruch dann sofort ab.
  context if _state_options.get().materialien in ("sofort", "seiten", "folgend") and _state_aufgaben.get().last().materialien.len() > 0 and _state_options.get().loesungen != "nur" and _stelle-bekannt() {
    if _state_options.get().materialien == "seiten" {
      pagebreak(weak: true)
    }
    show-materialien(curr: true)
  }
  // "sofort" solutions
  context if _state_options.get().loesungen == "sofort" {
    show-loesungen(curr: true, teil: 0)
  }
  // "folgend" solutions
  context if _state_options.get().loesungen == "folgend" {
    show-loesungen(curr: true)
  }
  // "nur"-Modus: Die Lösungen dieser Aufgabe werden erst beim Beginn der
  // nächsten Aufgabe bzw. am Dokumentende angezeigt (siehe oben), damit auch
  // nachträglich registrierte Lösungen von Teilaufgaben erfasst sind.
  // "keine-summe" mode: Zeige Punkte nur bei Aufgaben ohne Teilaufgaben
  context if get-punkte-anzeige(_state_options.get()) == "keine-summe" {
    let curr_idx = _state_current_aufgabe_index.get()
    // Endstand des Blocks: Teilaufgaben, die erst nach dem Aufgabenrumpf
    // kommen (Shortcodes), sind sonst noch nicht gezählt.
    let curr_aufg = _aufgaben-final().at(curr_idx)
    // Nur anzeigen, wenn es KEINE Teilaufgaben gibt
    if curr_aufg.teile == 0 {
      let points = get-points(none, idx: curr_idx)
      if points > 0 {
        block(text(weight: "bold", size: 1.4em, h(1fr) + format-punkte(teil: false, points)))
      }
    }
  }
  _state_in_aufgabe.update(false)
  _state_nach_aufgabe.update(true)
  _letzte-loesungen()
  // Abstand nach der Aufgabe (nach allem: Workspace, Materialien, Lösungen)
  v(1cm, weak: true)
}

/// Erstellt eine Teilaufgabe innerhalb einer `aufgabe()`.
///
/// Teilaufgaben werden automatisch nach dem in `set-options((teilaufgabe-numbering: ...))` 
/// konfigurierten Schema nummeriert (Standard: `"a)"`).
///
/// - item-label (content): Benutzerdefinierte Beschriftung statt automatischer Nummerierung. Default: `none`
/// - label (label): Label zur Referenzierung mit `@`. Default: `none`
/// - workspace (content): Optionaler Arbeitsbereich für diese Teilaufgabe. Default: `none`
/// - body (content): Inhalt der Teilaufgabe
/// -> content
#let teilaufgabe(
  item-label: none,
  label: none,
  workspace: none,
  body,
) = {
  _counter_aufgaben.step(level: 2)
  
  // State-Update AUSSERHALB des context-Blocks
  context {
    _state_aufgaben.update(all => {
      if all.len() > 0 {
        all.at(-1).teile += 1
      }
      all
    })
  }
  
  context {
    let all = _state_aufgaben.get()
    _state_ta_material_vorher.update(if all.len() > 0 { all.last().materialien.len() } else { 0 })
  }
  _state_in_teilaufgabe.update(true)
  // Rendering in separatem context-Block
  context {
    let curr_aufg = _counter_aufgaben.get().at(0)
    let curr_teil = _counter_aufgaben.get().at(1, default: 1)
    let curr_idx = _state_current_aufgabe_index.get()

    let opts = _state_options.get()
    // Inline-Berechnung für bessere Kompatibilität
    let punkte-anzeige = if type(opts.punkte) == dictionary {
      opts.punkte.at("anzeige", default: "aufgaben")
    } else {
      opts.punkte
    }
    let punkte-position = if type(opts.punkte) == dictionary {
      opts.punkte.at("position", default: opts.at("punkte-position", default: "ende"))
    } else {
      opts.at("punkte-position", default: "ende")
    }
    
    let ta-enum = enum(
      start: curr_teil,
      numbering: n => context [
        #let lbl = if item-label != none {
          item-label
        } else {
          let opts = _state_options.get()
          if opts.teilaufgabe-numbering == "a)" {
            numbering("a)", n)
          } else if opts.teilaufgabe-numbering == "1." {
            numbering("1.1", curr_aufg, n)
          } else {
            numbering("a)", n) // Fallback
          }
        }
        #let h = _theme-hook("teilaufgabe")
        #if h != none { h(lbl) } else { lbl }
      ],
      {
        // block statt box: Die Nummer steht an der ersten Zeile, auch wenn die
        // Teilaufgabe mit einer Tabelle oder Abbildung beginnt (mit box stand
        // sie an deren Unterkante).
        block(
          width: 100%,
          {
            align(left, {
              // Punkte am Rand (außerhalb des Dokuments, am rechten Seitenrand)
              if punkte-anzeige in ("teilaufgaben", "alle", "keine-summe") and punkte-position == "rand" {
                // Punkte werden am Ende des Dokuments berechnet und mit place am Rand platziert
                context {
                  let points = get-points(
                    none,
                    teil: _counter_aufgaben.get().at(1),
                    idx: curr_idx,
                  )
                  if points > 0 {
                    // Platziere Punkte am rechten Seitenrand (außerhalb des Textbereichs),
                    // linksbündig – auch wenn die Teilaufgabe in einem schmaleren
                    // Container (z. B. einer grid-Spalte) steht.
                    let inhalt = align(left, text(fill: black, size: 0.88em, hyphenate: false)[#box(width: 2cm, [#format-punkte(teil: true, points)])])
                    let rechts = _rechter-textrand()
                    if rechts == none {
                      place(right, dx: 2mm, box(width: 0cm, inhalt))
                    } else {
                      place(top + left, dx: rechts - here().position().x + 2mm, box(width: 0cm, inhalt))
                    }
                  }
                }
                body
              } else if punkte-position == "rand" {
                // position ist "rand", aber keine Teilaufgaben-Punkte aktiviert -> nur body
                body
              } else {
                // position ist "ende" -> body wird hier gerendert
                body
              }
              // Punkte am Ende (Standard-Verhalten)
              if punkte-anzeige in ("teilaufgaben", "alle", "keine-summe") and punkte-position == "ende" {
                context {
                  let points = get-points(
                    none,
                    teil: _counter_aufgaben.get().at(1),
                    idx: curr_idx,
                  )
                  if points > 0 {
                    // Mindestabstand zum Text, damit die BE nicht direkt am letzten Wort kleben
                    h(1.5em)
                    h(1fr)
                    box(
                      align(
                        top + right,
                        text(fill: black, size: 0.88em)[#format-punkte(teil: true, points)],
                      ),
                    )
                  }
                }
              }
              // Workspace
              if not workspace in (none, false) and opts.workspaces {
                if not _ist-flex-workspace(workspace) { workspace } else if page.height == auto { _flex-fest(workspace) }
              }
            })
          },
        )
      },
    )
    // Verweise (`@label`) im selben Schema wie die Teilaufgabe selbst
    let ta-numbering = if opts.teilaufgabe-numbering == "1." {
      (..n) => numbering("1.1", curr_aufg, curr_teil)
    } else { "a)" }
    // Eine Teilaufgabe, die länger ist als die Seite, bricht um.
    let ta-enum = _umbrechbar(ta-enum)
    show figure.where(kind: "teilaufgabe"): set block(breakable: true)
    let ta-fig = if label != none [
      #figure(kind: "teilaufgabe", supplement: "Teilaufgabe", ta-enum, numbering: ta-numbering) #if type(label) == std.label { label } else { std.label(label) }
    ] else [
      #figure(kind: "teilaufgabe", supplement: "Teilaufgabe", ta-enum, numbering: ta-numbering)
    ]
    // "nur"-Modus: Teilaufgabe unsichtbar layouten, damit loesung()/
    // erwartung() im Body trotzdem registriert werden (analog zu aufgabe()).
    if opts.loesungen == "nur" {
      place(hide(_ohne-umbruch(ta-fig)))
    } else {
      ta-fig
      if _ist-flex-workspace(workspace) and opts.workspaces and page.height != auto {
        // eingerückt wie der Inhalt der Teilaufgabe
        block(height: workspace.height, width: 100%, inset: (left: 1.6em), above: 0.4em, below: 0.6em, workspace)
      }
    }
  }
  _state_in_teilaufgabe.update(false)
  context if _state_options.get().loesungen == "sofort" {
    let curr_aufg = _counter_aufgaben.get().at(0)
    let curr_teil = if _counter_aufgaben.get().len() > 1 {
      _counter_aufgaben.get().at(1)
    } else { 0 }
    show-loesungen(curr: true, teil: curr_teil)
  }
  // Teilaufgabe nach dem Aufgabenrumpf (z. B. Shortcode `+ …` nach
  // `= Titel`): Die Ausgabe am Ende von aufgabe() ist schon gelaufen, daher
  // "folgend"-Lösungen und Materialien dieser Teilaufgabe hier ausgeben.
  context {
    let opts = _state_options.get()
    let all = _state_aufgaben.get()
    if _ausserhalb() and opts.loesungen != "nur" and all.len() > 0 {
      let curr_teil = _counter_aufgaben.get().at(1, default: 0)
      if opts.loesungen == "folgend" {
        show-loesungen(curr: true, teil: curr_teil)
      }
      if opts.materialien in ("sofort", "seiten", "folgend") {
        let aufg = all.last()
        let vorher = _state_ta_material_vorher.get()
        let neu = aufg.materialien.slice(calc.min(vorher, aufg.materialien.len()))
        if neu.len() > 0 {
          let inhalt = show-material((..aufg, materialien: neu), start: vorher)
          if opts.materialien == "seiten" { page(inhalt) } else { inhalt }
        }
      }
    } else if _ausserhalb() { _letzte-loesungen() }
  }
}

/// Registriert eine Lösung für die aktuelle Aufgabe oder Teilaufgabe.
///
/// Die Lösung wird automatisch der zuletzt erstellten Aufgabe oder Teilaufgabe
/// zugeordnet. Der Anzeigemodus wird über `set-options((loesungen: ...))` gesteuert.
///
/// - body (content): Inhalt der Lösung
/// -> none
#let loesung(body) = {
  context {
    let opts = _state_options.get()
    let curr_teil = if _counter_aufgaben.get().len() > 1 {
      _counter_aufgaben.get().at(1)
    } else { 0 }
    let in-aufgabe = _state_in_aufgabe.get()
    let in-teil = _state_in_teilaufgabe.get()

    // Außerhalb jeder Aufgabe, oder im Aufgabenrumpf nach einer Teilaufgabe
    // (dann ist deren Lösungsausgabe schon vorbei): an Ort und Stelle zeigen,
    // statt die Lösung einer Aufgabe zuzuordnen, deren Ausgabe schon lief.
    let frei = not in-aufgabe and not in-teil and (
      opts.loesungen in ("sofort", "folgend") or (opts.loesungen == "nur" and _state_aufgaben.get().len() == 0)
    )
    let nach-teil = in-aufgabe and not in-teil and curr_teil > 0 and opts.loesungen == "sofort"
    if frei or nach-teil {
      let titel = if nach-teil {
        let aufg-nr = _counter_aufgaben.get().at(0)
        [Lösung #if opts.teilaufgabe-numbering == "a)" { numbering("a)", curr_teil) } else { numbering("1.1", aufg-nr, curr_teil) }]
      } else [Lösung]
      _loesung-kasten(titel, body)
      return
    }

    // Store solution
    _state_aufgaben.update(all => {
      if all.len() > 0 {
        all
          .at(-1)
          .loesung
          .push((
            teil: curr_teil,
            body: body,
          ))
      }
      all
    })
    // Hinter der letzten Aufgabe eines Lösungsblatts
    if opts.loesungen == "nur" and _ausserhalb() and not in-teil { _letzte-loesungen() }
  }
}

/// Registriert eine Erwartung mit optionaler Punktzahl für die aktuelle Aufgabe oder Teilaufgabe.
///
/// Als Positionsargumente werden entweder nur der Beschreibungstext oder
/// erst die Punktzahl (int/float) dann der Beschreibungstext erwartet.
///
/// ```typ
/// #erwartung[Antwort ist nachvollziehbar begründet]
/// #erwartung(2)[Ergebnis korrekt berechnet]
/// ```
///
/// - ..args (any): Positionsargumente: optionale Punktzahl (integer oder float) + Beschreibungstext (content)
/// -> none
#let erwartung(..args) = {
  let pos-args = args.pos()
  let body = none
  let punkte = 0

  if pos-args.len() == 1 {
    // Single argument: body
    body = pos-args.at(0)
  } else if pos-args.len() == 2 {
    // Two arguments: title, body
    if type(pos-args.at(0)) in (int, float) {
      punkte = pos-args.at(0)
      body = pos-args.at(1)
    } else if type(pos-args.at(1)) in (int, float) {
      body = pos-args.at(0)
      punkte = pos-args.at(1)
    } else {
      panic("erwartung expects the second positional argument to be points (int or float)")
    }
  } else {
    panic("aufgabe expects 1 or 2 positional arguments")
  }
  context {
    let curr_teil = if _counter_aufgaben.get().len() > 1 {
      _counter_aufgaben.get().at(1)
    } else { 0 }

    _state_aufgaben.update(all => {
      if all.len() > 0 {
        all
          .at(-1)
          .erwartungen
          .push((
            teil: curr_teil,
            text: body,
            punkte: punkte,
          ))
      }
      all
    })
  }
}
