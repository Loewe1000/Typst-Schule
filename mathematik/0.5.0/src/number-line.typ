// Zahlenstrahl und Zahlengerade.
#import "@preview/cetz:0.4.2": canvas, draw, util
#import "internal/check.typ": fail, check-named, check-type, check-positional, show-value
#import "drawing.typ": ink, show-number, full-height

#let stop(message) = fail("mathematik", "zahlenstrahl", message)

/// Zeichnet einen Zahlenstrahl, bei negativen Zahlen eine Zahlengerade, mit
/// Marken, leeren Kästchen zum Ausfüllen und Sprüngen.
///
/// ```typ
/// #zahlenstrahl(domain: (0, 10), marks: ((at: 3, body: [A]), (at: 7.5, body: [B])))
/// #zahlenstrahl(domain: (0, 100), step: (50, 10), blanks: (20, 70))
/// #zahlenstrahl(domain: (-5, 5), arrows: ((from: -2, to: 3, body: $+5$),))
/// ```
///
/// - domain (array): erste und letzte Zahl `(von, bis)`
/// - step (int, float, array): Abstand der beschrifteten Striche; ein Array ist `(Hauptschritt, Nebenschritt)`
/// - numbers (auto, none, array, function): Zahlen an den Hauptstrichen: `auto` = alle, ein Array nur die genannten, eine Funktion macht aus dem Wert die Beschriftung (`n => $#n/4$`)
/// - marks (array): Marken über dem Strahl: Zahlen oder Dictionaries `(at: 3, body: [A], accent: red)`
/// - blanks (array): Kästchen unter dem Strahl: Zahlen (leer) oder Dictionaries `(at: 3, body: […])`; mit `lsg[3]` aus `arbeitsblatt` steht der Wert nur in der Lösung
/// - arrows (array): Sprünge als Bögen über dem Strahl: Dictionaries `(from: 2, to: 5, body: $+3$)`
/// - accent (color): Farbe der Marken und Sprünge
/// - width (length): Breite des Strahls ohne die Pfeilspitze
/// - ..deprecated (arguments): fängt falsche Namen ab, nimmt nichts an
/// -> content
#let zahlenstrahl(
  domain: (0, 10),
  step: 1,
  numbers: auto,
  marks: (),
  blanks: (),
  arrows: (),
  accent: rgb("#C0392B"),
  width: 12cm,
  ..deprecated,
) = {
  check-positional("mathematik", "zahlenstrahl", deprecated, hint: "den Bereich benennen: `zahlenstrahl(domain: (0, 10))`")
  check-named(
    "mathematik",
    "zahlenstrahl",
    deprecated,
    renamed: (range: "domain", labels: "numbers", jumps: "arrows"),
    allowed: ("domain", "step", "numbers", "marks", "blanks", "arrows", "accent", "width"),
  )
  let is-number(value) = type(value) in (int, float)
  if type(domain) != array or domain.len() != 2 or not domain.all(is-number) or domain.at(0) >= domain.at(1) {
    stop("`domain: " + show-value(domain) + "` ist kein Bereich – zwei Zahlen schreiben, die kleinere zuerst: `domain: (0, 10)`")
  }
  let (major, minor) = if type(step) == array and step.len() == 2 { step } else { (step, none) }
  for value in (major, minor) {
    if value != none and (not is-number(value) or value <= 0) {
      stop("`step: " + show-value(step) + "` – eine Zahl über 0 oder `(Hauptschritt, Nebenschritt)` schreiben, zum Beispiel `step: (10, 1)`")
    }
  }
  check-type("mathematik", "zahlenstrahl", "numbers", numbers, (auto, none, array, function), example: "(0, 5, 10)")
  check-type("mathematik", "zahlenstrahl", "accent", accent, color)
  check-type("mathematik", "zahlenstrahl", "width", width, length, example: "12cm")
  let (low, high) = domain
  if (high - low) / (if minor == none { major } else { minor }) > 1000 {
    stop("mehr als 1000 Striche – `step` größer wählen")
  }
  // Einträge vereinheitlichen und den Bereich prüfen
  let entries(name, values, allowed, keys) = {
    check-type("mathematik", "zahlenstrahl", name, values, array, example: "(3, 7)")
    values.map(value => {
      let entry = if is-number(value) and "at" in keys { (at: value) } else { value }
      if type(entry) != dictionary {
        stop("Eintrag `" + show-value(value) + "` in `" + name + "` – ein Dictionary mit " + keys.map(k => "`" + k + "`").join(" und ") + " schreiben")
      }
      check-named(
        "mathematik",
        "zahlenstrahl",
        entry,
        renamed: (pos: "at", label: "body", content: "body", color: "accent"),
        allowed: allowed,
        what: "Schlüssel",
      )
      for key in keys {
        if not is-number(entry.at(key, default: none)) { stop("Eintrag `" + show-value(value) + "` in `" + name + "` braucht `" + key + "` als Zahl") }
        if entry.at(key) < low or entry.at(key) > high {
          stop("`" + key + ": " + show-value(entry.at(key)) + "` in `" + name + "` liegt außerhalb von `domain`")
        }
      }
      entry
    })
  }
  let marks = entries("marks", marks, ("at", "body", "accent"), ("at",))
  let blanks = entries("blanks", blanks, ("at", "body"), ("at",))
  let arrows = entries("arrows", arrows, ("from", "to", "body", "accent"), ("from", "to"))

  // Vielfache des Schritts im Bereich
  let multiples(size) = {
    let first = int(calc.ceil(low / size - 1e-9))
    let last = int(calc.floor(high / size + 1e-9))
    range(first, last + 1).map(i => calc.round(i * size, digits: 10))
  }
  let majors = multiples(major)
  let close(p, q) = calc.abs(p - q) < 1e-6 * calc.max(1, high - low)
  let name-of(value) = if type(numbers) == function { numbers(value) } else { show-number(value) }
  let named = if numbers == none { () } else if type(numbers) == array { numbers } else { majors }

  context {
    let total = width.to-absolute() / 1cm
    let x(value) = (value - low) / (high - low) * total
    let start = if low < 0 { -0.5 } else { 0 }
    box(canvas(length: 1cm, {
      draw.line((start, 0), (total + 0.6, 0), stroke: 0.9pt + ink)
      draw.mark((total + 0.6, 0), (total + 1, 0), symbol: "stealth", fill: ink, stroke: 0.1pt + ink, scale: 1.1, anchor: "tip")
      if minor != none {
        for value in multiples(minor) { draw.line((x(value), -0.1), (x(value), 0.1), stroke: 0.6pt + ink) }
      }
      for value in majors { draw.line((x(value), -0.18), (x(value), 0.18), stroke: 0.9pt + ink) }
      for value in named {
        if blanks.any(entry => close(entry.at, value)) { continue }
        draw.content((x(value), -0.28), anchor: "north", padding: 0mm, full-height(name-of(value)))
      }
      for entry in blanks {
        let body = entry.at("body", default: none)
        if body != none { body = full-height(body) }
        draw.line((x(entry.at), 0), (x(entry.at), -0.36), stroke: 0.6pt + ink)
        draw.get-ctx(ctx => {
          let (w, h) = if body == none { (0, 0) } else { util.measure(ctx, body) }
          let (w, h) = (calc.max(0.9, w + 0.2), calc.max(0.62, h + 0.2))
          draw.rect((x(entry.at) - w / 2, -0.36 - h), (x(entry.at) + w / 2, -0.36), fill: white, stroke: 0.6pt + luma(90), radius: 0.5mm)
          if body != none { draw.content((x(entry.at), -0.36 - h / 2), padding: 0mm, body) }
        })
      }
      // Sprünge: Bögen, deren Höhe mit der Weite wächst
      let tallest = 0
      for entry in arrows {
        let paint = entry.at("accent", default: accent)
        let (p, q) = (x(entry.at("from")), x(entry.at("to")))
        let rise = calc.clamp(calc.abs(q - p) * 0.35, 0.45, 1.1)
        draw.bezier(
          (p, 0.22),
          (q, 0.22),
          (p + (q - p) * 0.25, 0.22 + rise * 4 / 3),
          (p + (q - p) * 0.75, 0.22 + rise * 4 / 3),
          stroke: 1pt + paint,
          mark: (end: "stealth", fill: paint, stroke: 0.1pt + paint, scale: 0.9),
        )
        if entry.at("body", default: none) != none {
          draw.content(((p + q) / 2, 0.22 + rise + 0.1), anchor: "south", padding: 0mm, full-height(text(fill: paint, entry.body)))
        }
      }
      for entry in marks {
        let paint = entry.at("accent", default: accent)
        draw.line((x(entry.at), 0), (x(entry.at), 0.5), stroke: 0.8pt + paint)
        draw.circle((x(entry.at), 0), radius: 0.075, fill: paint, stroke: none)
        if entry.at("body", default: none) != none {
          draw.content((x(entry.at), 0.58), anchor: "south", padding: 0mm, full-height(text(fill: paint, entry.body)))
        }
      }
    }))
  }
}
