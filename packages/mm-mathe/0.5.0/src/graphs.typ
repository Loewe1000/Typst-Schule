// Funktionsgraphen im Koordinatensystem.
#import "@preview/cetz:0.4.2": canvas, draw
#import "@preview/cetz-plot:0.1.3": plot
#import "@preview/fancy-units:0.1.1": unit as fancy-unit
#import "daten.typ": prefix-scale
#import "functions.typ": to-function, defined-segments, sample-segment, find-intersections
#import "internal/check.typ": fail, check-named, check-value, check-type, show-value
#import "tick-numbers.typ": major-ticks, number-ground, points-near-axes, place-numbers, automatic-step, fitting-step, number-interval

// Zehn gut unterscheidbare Farben; Graphen, Flächen und Messreihen nehmen sie
// der Reihe nach.
#let palette = (
  rgb("#1F77B4"), // Blau
  rgb("#D62728"), // Rot
  rgb("#2CA02C"), // Grün
  rgb("#FF7F0E"), // Orange
  rgb("#9467BD"), // Violett
  rgb("#8C564B"), // Braun
  rgb("#E377C2"), // Pink
  rgb("#7F7F7F"), // Grau
  rgb("#BCBD22"), // Olivgrün
  rgb("#17BECF"), // Cyan
)

#let corners = ("top-left", "top-right", "bottom-left", "bottom-right")

// Lage einer Punktbeschriftung → Richtung vom Punkt aus: (rechts, unten).
#let mark-directions = (
  "top-right": (1, -1),
  "top-left": (-1, -1),
  "bottom-right": (1, 1),
  "bottom-left": (-1, 1),
  "top": (0, -1),
  "bottom": (0, 1),
  "right": (1, 0),
  "left": (-1, 0),
)

#let is-number(value) = type(value) in (int, float)
#let is-term(value) = type(value) in (function, content)
#let is-pair(value) = type(value) == array and value.len() == 2 and value.all(is-number)

#let stop(message) = fail("mm-mathe", "graphen", message)

#let check-accent(name, value, allowed: (color, auto)) = check-type("mm-mathe", "graphen", name, value, allowed)

// Ein Parameter, der ein Array aus Dictionaries erwartet, nimmt keine Kurzform an.
#let check-entries(name, value, example) = {
  if type(value) == dictionary {
    stop("`" + name + "` erwartet ein Array, bekam ein einzelnes Dictionary – in ein Array setzen: `" + name + ": ((…),)`")
  }
  check-type("mm-mathe", "graphen", name, value, array, example: example)
}

// „Wert je Ziel“: ein Wert für beide Achsen oder `(x: …, y: …)`.
#let axis-pair(value, default) = {
  if type(value) == dictionary {
    check-named("mm-mathe", "graphen", value, allowed: ("x", "y"), what: "Schlüssel")
    (x: value.at("x", default: default), y: value.at("y", default: default))
  } else {
    (x: value, y: value)
  }
}

// Zerlegt einen stroke in ein Dictionary seiner gesetzten Felder.
#let stroke-fields(value) = {
  let resolved = std.stroke(value)
  let fields = (:)
  for (key, field) in (
    paint: resolved.paint,
    thickness: resolved.thickness,
    cap: resolved.cap,
    join: resolved.join,
    dash: resolved.dash,
    miter-limit: resolved.miter-limit,
  ) {
    if field != auto { fields.insert(key, field) }
  }
  fields
}

// Ein Positionsargument von `graphen` → (term, domain, stroke, labels).
#let resolve-graph(definition, index, base-stroke) = {
  let default-accent = palette.at(calc.rem(index, palette.len()))
  if is-term(definition) {
    let fields = base-stroke
    if "paint" not in fields { fields.insert("paint", default-accent) }
    return (term: to-function(definition), domain: auto, stroke: fields, labels: ())
  }
  if type(definition) != dictionary {
    stop(
      "Positionsargument `"
        + show-value(definition)
        + "` ("
        + repr(type(definition))
        + ") ist kein Graph – einen Term (`$x^2$`), eine Funktion (`x => x * x`) oder ein Dictionary (`(term: $x^2$, accent: red)`) übergeben",
    )
  }
  check-named(
    "mm-mathe",
    "graphen",
    definition,
    allowed: ("term", "domain", "stroke", "accent", "labels"),
    what: "Schlüssel",
  )
  if "term" not in definition {
    stop("Graph ohne `term` – den Funktionsterm angeben: `(term: $x^2$)`")
  }
  if not is-term(definition.term) {
    check-type("mm-mathe", "graphen", "term", definition.term, (content, function), example: "$x^2$")
  }
  let domain = definition.at("domain", default: auto)
  if domain != auto and not is-pair(domain) {
    stop("`domain: " + show-value(domain) + "` ist kein Bereich – zwei Zahlen schreiben: `domain: (0, 3)`")
  }
  let accent = definition.at("accent", default: auto)
  check-accent("accent", accent)

  let fields = if "stroke" in definition {
    check-type("mm-mathe", "graphen", "stroke", definition.stroke, (length, color, stroke, dictionary), example: "2pt + red")
    let own = stroke-fields(definition.stroke)
    // `accent` gewinnt gegen die Farbe im Strich.
    if accent != auto { own.insert("paint", accent) }
    own
  } else {
    let own = base-stroke
    if accent != auto {
      own.insert("paint", accent)
    } else if "paint" not in own {
      own.insert("paint", default-accent)
    }
    own
  }

  let labels = definition.at("labels", default: ())
  check-entries("labels", labels, "((x: 2, body: $f$),)")
  let resolved-labels = ()
  for label in labels {
    if type(label) != dictionary {
      stop(
        "Eintrag `"
          + show-value(label)
          + "` in `labels` eines Graphen ist kein Dictionary – zum Beispiel `(x: 2, body: $f$)`",
      )
    }
    check-named(
      "mm-mathe",
      "graphen",
      label,
      allowed: ("x", "body", "position", "fill", "font-size", "text-fill", "distance", "rotation"),
      what: "Schlüssel",
    )
    if "x" not in label {
      stop("Beschriftung eines Graphen ohne `x` – die Stelle angeben: `(x: 2, body: $f$)`")
    }
    if "body" not in label {
      stop("Beschriftung eines Graphen ohne `body` – den Text angeben: `(x: 2, body: $f$)`")
    }
    check-type("mm-mathe", "graphen", "x", label.x, (int, float), example: "(x: 2, body: $f$)")
    let position = label.at("position", default: "top-right")
    check-value("mm-mathe", "graphen", "position", position, corners)
    let font-size = label.at("font-size", default: auto)
    check-type("mm-mathe", "graphen", "font-size", font-size, (length, auto))
    let text-fill = label.at("text-fill", default: auto)
    check-accent("text-fill", text-fill)
    let distance = label.at("distance", default: 1mm)
    check-type("mm-mathe", "graphen", "distance", distance, length)
    let rotation = label.at("rotation", default: 0deg)
    check-type("mm-mathe", "graphen", "rotation", rotation, angle)
    resolved-labels.push((
      x: label.x,
      body: label.body,
      position: position,
      fill: label.at("fill", default: white),
      font-size: font-size,
      text-fill: if text-fill != auto { text-fill } else { fields.at("paint", default: black) },
      distance: distance,
      rotation: rotation,
    ))
  }

  (term: to-function(definition.term), domain: domain, stroke: fields, labels: resolved-labels)
}

// Ein Eintrag in `areas` → (domain, lower, upper, fill).
#let resolve-area(definition, index, x-range, sample-count) = {
  if type(definition) != dictionary {
    stop(
      "Eintrag `"
        + show-value(definition)
        + "` in `areas` ist kein Dictionary – zum Beispiel `(term: $x^2$, domain: (0, 2))` oder `(between: ($f$, $g$), domain: \"intersections\")`",
    )
  }
  check-named(
    "mm-mathe",
    "graphen",
    definition,
    allowed: ("term", "between", "domain", "fill"),
    what: "Schlüssel",
  )
  if "term" in definition and "between" in definition {
    stop("`term` und `between` zugleich in einem Eintrag von `areas` – nur eines schreiben")
  }
  if "term" not in definition and "between" not in definition {
    stop(
      "Eintrag in `areas` ohne `term` und ohne `between` – `(term: $f$)` für die Fläche zur x-Achse oder `(between: ($f$, $g$))` schreiben",
    )
  }
  let (lower, upper) = if "between" in definition {
    let between = definition.between
    if type(between) != array or between.len() != 2 or not between.all(is-term) {
      stop("`between: " + show-value(between) + "` – zwei Terme oder Funktionen angeben: `between: ($f$, $g$)`")
    }
    (to-function(between.at(0)), to-function(between.at(1)))
  } else {
    if not is-term(definition.term) {
      check-type("mm-mathe", "graphen", "term", definition.term, (content, function), example: "$x^2$")
    }
    (x => 0, to-function(definition.term))
  }

  let fill = definition.at(
    "fill",
    default: palette.at(calc.rem(index, palette.len())).saturate(100%).lighten(60%).transparentize(50%),
  )
  check-accent("fill", fill, allowed: (color, gradient, tiling))

  let domain = definition.at("domain", default: auto)
  if type(domain) == str {
    check-value(
      "mm-mathe",
      "graphen",
      "domain",
      domain,
      (auto, "intersections", array),
    )
    // Grenzen sind die äußersten Schnitt- und Berührstellen im x-Bereich
    let hits = find-intersections(lower, upper, x-range.at(0), x-range.at(1), count: sample-count)
    domain = if hits.len() >= 2 {
      (hits.first().x, hits.last().x)
    } else if hits.len() == 1 and not hits.first().touching {
      // Nur eine Schnittstelle: bis zum näheren Rand des x-Bereichs
      let hit = hits.first().x
      let middle = (x-range.at(0) + x-range.at(1)) / 2
      if middle < hit { (x-range.at(0), hit) } else { (hit, x-range.at(1)) }
    } else {
      x-range
    }
  } else if domain == auto {
    domain = x-range
  } else if not is-pair(domain) {
    stop(
      "`domain: "
        + show-value(domain)
        + "` in `areas` ist kein Bereich – zwei Zahlen (`domain: (0, 3)`) oder `domain: \"intersections\"` schreiben",
    )
  }

  (domain: domain, lower: lower, upper: upper, fill: fill)
}

// Beschriftung eines Punkts, vom Punkt aus in echten Längen verschoben. In
// `plot.annotate` rechnet cetz-plot Textmaße in Einheiten der Achsen und ohne
// die nach oben zeigende y-Achse; ein CeTZ-Anker säße deshalb falsch.
#let mark-label(mark) = box(width: 0mm, height: 0mm, context {
  let extent = measure(mark.body)
  let (x, y) = mark.direction
  place(
    top + left,
    dx: x * mark.distance + (x - 1) / 2 * extent.width,
    dy: y * mark.distance + (y - 1) / 2 * extent.height,
    box(width: extent.width, mark.body),
  )
})

// Ein Eintrag in `marks` → (at, body, direction, distance, symbol, stroke, fill).
#let resolve-mark(definition) = {
  if type(definition) == array {
    if is-pair(definition) {
      stop(
        "Eintrag `"
          + show-value(definition)
          + "` in `marks` ist kein Dictionary – `(at: "
          + show-value(definition)
          + ")` schreiben",
      )
    }
    if definition.len() == 2 and is-pair(definition.at(0)) {
      stop(
        "Eintrag `"
          + show-value(definition)
          + "` in `marks` ist kein Dictionary – `(at: "
          + show-value(definition.at(0))
          + ", body: […])` schreiben",
      )
    }
  }
  if type(definition) != dictionary {
    stop("Eintrag `" + show-value(definition) + "` in `marks` ist kein Dictionary – zum Beispiel `(at: (1, 2), body: [P])`")
  }
  check-named(
    "mm-mathe",
    "graphen",
    definition,
    allowed: ("at", "body", "position", "distance", "symbol", "stroke", "fill", "accent"),
    what: "Schlüssel",
  )
  if "at" not in definition {
    stop("Eintrag in `marks` ohne `at` – den Punkt angeben: `(at: (1, 2), body: [P])`")
  }
  if not is-pair(definition.at("at")) {
    stop("`at: " + show-value(definition.at("at")) + "` ist kein Punkt – zwei Zahlen schreiben: `at: (1, 2)`")
  }
  let position = definition.at("position", default: "top-right")
  check-value("mm-mathe", "graphen", "position", position, mark-directions.keys())
  let distance = definition.at("distance", default: 2mm)
  check-type("mm-mathe", "graphen", "distance", distance, length)
  let symbol = definition.at("symbol", default: "x")
  check-type("mm-mathe", "graphen", "symbol", symbol, str, example: "\"x\", \"o\" oder \"square\"")

  let mark-stroke = definition.at("stroke", default: black)
  let mark-fill = definition.at("fill", default: none)
  if "accent" in definition {
    check-accent("accent", definition.accent, allowed: (color,))
    mark-stroke = definition.accent
    if mark-fill == none { mark-fill = definition.accent }
  }

  (
    at: definition.at("at"),
    body: definition.at("body", default: none),
    direction: mark-directions.at(position),
    distance: distance,
    symbol: symbol,
    stroke: mark-stroke,
    // Ohne eigene Füllung trägt das Symbol die Farbe seines Rands.
    fill: if mark-fill != none { mark-fill } else {
      let paint = std.stroke(mark-stroke).paint
      if paint == auto { black } else { paint }
    },
  )
}

// Eine Messreihe aus `datasets`: Datensatz aus physik oder Zahlenreihe.
#let resolve-series(value, axis) = {
  if type(value) == array {
    return (name: if axis == "x" { $x$ } else { $y$ }, unit: none, prefix: none, values: value)
  }
  if type(value) == dictionary and "values" in value {
    return value
  }
  stop(
    "`"
      + axis
      + ": "
      + show-value(value)
      + "` ist keine Messreihe – einen `datensatz` aus physik oder ein Array aus Zahlen angeben",
  )
}

// Ein Eintrag in `datasets` → (x, y, symbol, style, accent).
#let resolve-dataset(definition, index) = {
  if type(definition) != dictionary {
    stop(
      "Eintrag `"
        + show-value(definition)
        + "` in `datasets` ist kein Dictionary – zum Beispiel `(x: t, y: s)` oder `(x: (0, 1, 2), y: (0, 1, 4))`",
    )
  }
  check-named(
    "mm-mathe",
    "graphen",
    definition,
    allowed: ("x", "y", "symbol", "fill", "stroke", "accent"),
    what: "Schlüssel",
  )
  if "x" not in definition or "y" not in definition {
    stop("Eintrag in `datasets` ohne `x` oder `y` – beide Messreihen angeben: `(x: t, y: s)`")
  }
  let accent = definition.at("accent", default: auto)
  check-accent("accent", accent)
  if accent == auto { accent = palette.at(calc.rem(index, palette.len())) }
  let symbol = definition.at("symbol", default: "x")
  check-type("mm-mathe", "graphen", "symbol", symbol, str, example: "\"x\", \"o\" oder \"square\"")

  let style = (fill: accent, stroke: accent + 1.25pt)
  if "fill" in definition { style.insert("fill", definition.fill) }
  if "stroke" in definition { style.insert("stroke", definition.stroke) }

  (
    x: resolve-series(definition.x, "x"),
    y: resolve-series(definition.y, "y"),
    symbol: symbol,
    style: style,
  )
}

// Achsenbeschriftung aus einem Datensatz: „Name in Einheit“.
#let series-label(series, fallback) = {
  let name = if series.at("name", default: none) == none { fallback } else { series.name }
  let unit = series.at("unit", default: none)
  if unit != none and unit != "" {
    [#name in #fancy-unit(per-mode: "fraction")[#unit]]
  } else {
    name
  }
}

/// Zeichnet Funktionsgraphen in ein Koordinatensystem.
///
/// Die Positionsargumente sind die Graphen: ein Term im Formelsatz (`$x^2$`),
/// eine Funktion (`x => x * x`) oder ein Dictionary mit den Schlüsseln
/// `term`, `domain` (Bereich `(von, bis)`), `stroke`, `accent` (Farbe von
/// Linie und Beschriftung, gewinnt gegen eine Farbe in `stroke`; `auto` =
/// Palettenfarbe nach Position) und `labels`
/// (Array aus Beschriftungen mit `x`, `body`, `position`, `fill`, `font-size`,
/// `text-fill`, `distance`, `rotation`).
///
/// Wo ein Term nicht definiert ist (`$sqrt(x)$` für $x < 0$, `$ln(x)$`,
/// `$1/x$` bei 0), bleibt der Graph leer. Eine eigene Funktion liefert dort
/// `none`: `x => if x < 0 { none } else { calc.sqrt(x) }`; einen Rechenfehler in
/// ihr kann das Paket nicht abfangen.
///
/// ```typ
/// #graphen($x^2$, $2 x - 1$, domain: (x: (-3, 3), y: (-2, 10)))
/// ```
///
/// - width (auto, length): Breite des Koordinatensystems; `auto` = 1cm je Einheit der x-Achse
/// - height (auto, length): Höhe des Koordinatensystems; `auto` = 1cm je Einheit der y-Achse
/// - domain (auto, array, dictionary): Achsenbereich `(von, bis)` für beide Achsen oder je Achse als `(x: …, y: …)`; `auto` = `(-5, 5)`, mit `datasets` deren Bereich
/// - step (auto, int, float, array, dictionary, none): Schrittweite der Teilstriche für beide Achsen oder je Achse als `(x: …, y: …)`; ein Array ist `(Hauptschritt, Nebenschritt)`, `none` = keine Teilstriche, `auto` = 1 (mit `datasets` passend zu deren Bereich) und so viel größer, dass sich die Achsenzahlen nicht überlappen. Bei einem festen Schritt bleiben Zahlen weg, die keinen Platz haben. Achsen ab 100000 und unter 0,001 tragen Zahlen der Form a · 10ⁿ
/// - labels (auto, array): Achsenbeschriftungen `(x-Achse, y-Achse)`; ein Eintrag ist Inhalt, Text, `none` oder `auto` ($x$ und $y$, mit `datasets` deren Name und Einheit)
/// - grid-lines (none, str, dictionary): Gitterlinien für beide Achsen oder je Achse als `(x: …, y: …)`: `"all"`, `"major"`, `"minor"` oder `none`
/// - graded-grid (bool): Gitter in zwei Stärken: Linien der Hauptschritte kräftiger, die der Nebenschritte feiner
/// - avoid-graphs (bool): Achsenzahlen weichen aus, wo ein Graph, ein Punkt oder eine andere Zahl liegt, und stehen auf weißem Grund
/// - stroke (length, color, stroke, dictionary): Strich aller Graphen; nennt er keine Farbe, bekommt jeder Graph seine Palettenfarbe
/// - sample-count (int): Stützstellen je Graph und Fläche; mehr ergibt glattere Kurven
/// - areas (array): Flächen als Array aus Dictionaries mit `term` (Fläche zwischen Graph und x-Achse) oder `between` (zwei Terme), dazu `domain` (`(von, bis)`, `auto` = der in `domain` angegebene x-Bereich, sonst `(-5, 5)`, oder `"intersections"` = zwischen den äußersten Schnitt- oder Berührstellen) und `fill`
/// - datasets (array): Messreihen als Array aus Dictionaries mit `x` und `y` (je ein `datensatz` aus physik oder ein Array aus Zahlen), dazu `symbol`, `fill`, `stroke` und `accent` (Farbe für Rand und Füllung des Symbols)
/// - marks (array): beschriftete Punkte als Array aus Dictionaries mit `at` (Punkt `(x, y)`), `body`, `position` (Lage der Beschriftung: `"top-right"`, `"top-left"`, `"bottom-right"`, `"bottom-left"`, `"top"`, `"bottom"`, `"left"`, `"right"`), `distance`, `symbol`, `stroke`, `fill` und `accent`
/// - annotations (array, none): CeTZ-Zeichenbefehle in den Koordinaten des Diagramms, zum Beispiel `{ draw.line((0, 0), (2, 3)) }` mit `draw` aus cetz
/// - ..args (arguments): Positionsargumente sind die Graphen; benannte Argumente nimmt der Sink nicht an, er fängt nur unbekannte Namen ab
/// -> content
#let graphen(
  width: auto,
  height: auto,
  domain: auto,
  step: auto,
  labels: auto,
  grid-lines: "all",
  graded-grid: false,
  avoid-graphs: false,
  stroke: 1.5pt,
  sample-count: 200,
  areas: (),
  datasets: (),
  marks: (),
  annotations: (),
  ..args,
) = {
  // 1. Sink: unbekannte Parameter
  check-named(
    "mm-mathe",
    "graphen",
    args,
    allowed: (
      "width",
      "height",
      "domain",
      "step",
      "labels",
      "grid-lines",
      "graded-grid",
      "avoid-graphs",
      "stroke",
      "sample-count",
      "areas",
      "datasets",
      "marks",
      "annotations",
    ),
  )

  // 2. Typen und Werte
  for (name, value) in (width: width, height: height) {
    check-type("mm-mathe", "graphen", name, value, (length, auto), example: "8cm")
    if value != auto and value.em != 0 {
      stop("`" + name + ": " + show-value(value) + "` – eine Länge ohne `em` angeben, zum Beispiel `8cm`")
    }
  }
  check-type("mm-mathe", "graphen", "domain", domain, (array, dictionary, auto), example: "(-5, 5) oder (x: (0, 10))")
  let domains = axis-pair(domain, auto)
  for (axis, value) in domains {
    if value != auto and not is-pair(value) {
      stop("`domain` der " + axis + "-Achse ist `" + show-value(value) + "` – zwei Zahlen schreiben: `(-5, 5)`")
    }
  }
  check-type(
    "mm-mathe",
    "graphen",
    "step",
    step,
    (int, float, array, dictionary, none, auto),
    example: "1, (1, 0.5) oder (x: 2)",
  )
  let steps = axis-pair(step, auto)
  for (axis, value) in steps {
    if value != auto and value != none and not is-number(value) and not is-pair(value) {
      stop(
        "`step` der "
          + axis
          + "-Achse ist `"
          + show-value(value)
          + "` – eine Zahl, `(Hauptschritt, Nebenschritt)`, `none` oder `auto` schreiben",
      )
    }
  }
  check-type("mm-mathe", "graphen", "labels", labels, (array, auto), example: "([$t$ in s], [$s$ in m])")
  if labels != auto and labels.len() != 2 {
    stop(
      "`labels` hat "
        + str(labels.len())
        + (if labels.len() == 1 { " Eintrag" } else { " Einträge" })
        + " – genau zwei schreiben: `labels: (x-Achse, y-Achse)`, zum Beispiel `([$t$], auto)`",
    )
  }
  if labels != auto {
    for entry in labels {
      check-type("mm-mathe", "graphen", "labels", entry, (content, str, auto, none), example: "([$t$ in s], auto)")
    }
  }
  let grid-values = (none, "major", "minor", "all")
  check-value("mm-mathe", "graphen", "grid-lines", grid-lines, grid-values + (dictionary,))
  let grids = axis-pair(grid-lines, "all")
  for (axis, value) in grids {
    check-value("mm-mathe", "graphen", "grid-lines." + axis, value, grid-values)
  }
  check-type("mm-mathe", "graphen", "graded-grid", graded-grid, bool)
  check-type("mm-mathe", "graphen", "avoid-graphs", avoid-graphs, bool)
  check-type("mm-mathe", "graphen", "stroke", stroke, (length, color, std.stroke, dictionary), example: "1.5pt")
  check-type("mm-mathe", "graphen", "sample-count", sample-count, int)
  if is-term(areas) or (type(areas) == array and areas.len() == 2 and areas.all(is-term)) {
    stop(
      "`areas` erwartet Dictionaries, bekam nackte Terme – ausschreiben: `areas: ((term: $f$, domain: \"intersections\"),)` oder `areas: ((between: ($f$, $g$), domain: \"intersections\"),)`",
    )
  }
  check-entries("areas", areas, "((term: $x^2$, domain: (0, 2)),)")
  if (
    type(datasets) == array
      and datasets.len() == 2
      and datasets.all(entry => type(entry) == array or (type(entry) == dictionary and "x" not in entry))
  ) {
    stop("`datasets` erwartet Dictionaries, bekam nackte Messreihen – `datasets: ((x: …, y: …),)` schreiben")
  }
  check-entries("datasets", datasets, "((x: t, y: s),)")
  if is-pair(marks) {
    stop("`marks: " + show-value(marks) + "` ist ein nacktes Zahlenpaar – `marks: ((at: " + show-value(marks) + "),)` schreiben")
  }
  check-entries("marks", marks, "((at: (1, 2), body: [P]),)")
  check-type("mm-mathe", "graphen", "annotations", annotations, (array, none), example: "{ draw.line((0, 0), (2, 3)) }")

  // Dezimalkomma in den Achsenzahlen
  show math.equation: it => {
    show regex("\d+\.\d+"): number => number.text.replace(".", ",")
    it
  }

  // 3. Messreihen: Punkte, Achsenbereich und Achsenbeschriftung
  let series = datasets.enumerate().map(((index, definition)) => resolve-dataset(definition, index))
  let point-sets = ()
  let data-ranges = (x: none, y: none)
  let data-labels = (x: none, y: none)
  if series.len() > 0 {
    for axis in ("x", "y") {
      let units = series.map(entry => entry.at(axis).at("unit", default: none))
      if units.dedup().len() > 1 {
        stop(
          "die "
            + axis
            + "-Messreihen haben verschiedene Einheiten ("
            + units.dedup().map(unit => "`" + show-value(unit) + "`").join(", ")
            + ") – alle in derselben Einheit angeben",
        )
      }
      data-labels.insert(axis, series-label(series.first().at(axis), if axis == "x" { $x$ } else { $y$ }))
    }
    let all-values = (x: (), y: ())
    for entry in series {
      // Werte mit Vorsatz (`prefix: "m"`) in die Einheit der Achse umrechnen
      let x-factor = prefix-scale(entry.x.at("prefix", default: none), entry.x.at("unit", default: none))
      let y-factor = prefix-scale(entry.y.at("prefix", default: none), entry.y.at("unit", default: none))
      let points = ()
      for (x-value, y-value) in entry.x.values.zip(entry.y.values) {
        // Leere und frei gesetzte Zellen überspringen
        if is-number(x-value) and is-number(y-value) {
          points.push((x-value * x-factor, y-value * y-factor))
          all-values.x.push(x-value * x-factor)
          all-values.y.push(y-value * y-factor)
        }
      }
      // Eine Messreihe ohne Zahlen (zum Beispiel aus `messdaten`) zeichnet nichts.
      if points.len() > 0 {
        point-sets.push((points: points, symbol: entry.symbol, style: entry.style))
      }
    }
    // Achsenbereich mit 10 % Rand
    for axis in ("x", "y") {
      let values = all-values.at(axis)
      if values.len() > 0 {
        let low = calc.min(..values)
        let high = calc.max(..values)
        let margin = (high - low) * 0.1
        data-ranges.insert(axis, (low - margin, high + margin))
      }
    }
  }

  // 4. Achsen: Bereich, Beschriftung, Schritte, Gitter, Größe
  let ranges = (:)
  let axis-labels = (:)
  let ticks = (:)
  let decimals = (:)
  let exponents = (:)
  for (index, axis) in ("x", "y").enumerate() {
    let axis-range = if domains.at(axis) != auto {
      domains.at(axis)
    } else if data-ranges.at(axis) != none {
      data-ranges.at(axis)
    } else {
      (-5, 5)
    }
    ranges.insert(axis, axis-range)

    let label = if labels == auto { auto } else { labels.at(index) }
    if label == auto {
      label = if data-labels.at(axis) != none { data-labels.at(axis) } else if axis == "x" { [$x$] } else { [$y$] }
    }
    axis-labels.insert(axis, label)

    // (Hauptschritt, Nebenschritt); `auto` wird unten passend zur Schriftgröße gewählt
    let value = steps.at(axis)
    let tick = if value == auto {
      auto
    } else if value == none {
      (none, none)
    } else if type(value) == array {
      (value.at(0), value.at(1))
    } else {
      (value, value / 2)
    }
    ticks.insert(axis, tick)

    // Nachkommastellen der Achsenzahlen: zwei wie bisher; nur ein sehr kleiner
    // Bereich mit automatischem Schritt braucht mehr, sonst stünde dieselbe
    // Zahl mehrfach an der Achse.
    let span = calc.abs(axis-range.at(1) - axis-range.at(0))
    let digits = if value == auto and datasets.len() > 0 and span > 0 and span < 0.5 {
      calc.max(2, int(calc.ceil(-calc.log(span))) + 2)
    } else {
      2
    }
    decimals.insert(axis, digits)

    // Sehr große und sehr kleine Achsenzahlen stehen als a · 10ⁿ da, mit
    // derselben Hochzahl an der ganzen Achse; sonst `none`.
    let largest = calc.max(..axis-range.map(calc.abs))
    let small-step = tick != auto and is-number(tick.at(0)) and tick.at(0) > 0 and tick.at(0) < 1e-3
    exponents.insert(axis, if largest >= 1e5 or (largest > 0 and largest < 1e-3) or (small-step and largest < 1e-2) {
      int(calc.floor(calc.log(largest) + 1e-9))
    })
  }
  let plot-grid(value) = if value == none { false } else if value == "all" { "both" } else { value }
  let plot-width = if width == auto { calc.abs(ranges.x.at(1) - ranges.x.at(0)) } else { width / 1cm }
  let plot-height = if height == auto { calc.abs(ranges.y.at(1) - ranges.y.at(0)) } else { height / 1cm }

  // 5. Graphen, Flächen, Punkte
  let to-canvas(x, y) = (
    (x - ranges.x.at(0)) / (ranges.x.at(1) - ranges.x.at(0)) * plot-width,
    (y - ranges.y.at(0)) / (ranges.y.at(1) - ranges.y.at(0)) * plot-height,
  )
  let to-data(x, y) = (
    ranges.x.at(0) + x / plot-width * (ranges.x.at(1) - ranges.x.at(0)),
    ranges.y.at(0) + y / plot-height * (ranges.y.at(1) - ranges.y.at(0)),
  )
  let base-stroke = stroke-fields(stroke)
  let graphs = args.pos().enumerate().map(((index, definition)) => resolve-graph(definition, index, base-stroke))
  // Flächen richten sich nach dem angegebenen x-Bereich, nicht
  // nach dem Bereich der Messreihen.
  let area-range = if domains.x != auto { domains.x } else { (-5, 5) }
  let resolved-areas = areas
    .enumerate()
    .map(((index, definition)) => resolve-area(definition, index, area-range, sample-count))
  let resolved-marks = marks.map(resolve-mark)

  let grid-stroke = (paint: rgb("#AAAAAA").lighten(10%), dash: "solid", thickness: 0.5pt)
  let major-stroke = if graded-grid { (paint: luma(150), dash: "solid", thickness: 0.7pt) } else { grid-stroke }
  let minor-stroke = if graded-grid { (paint: luma(205), dash: "solid", thickness: 0.4pt) } else { grid-stroke }

  // Achsenzahl als a · 10ⁿ
  let power-number(value, axis) = {
    let exponent = exponents.at(axis)
    // Als Division, weil 10⁻ⁿ keine genaue Gleitkommazahl ist
    let scaled(value) = if exponent < 0 { value * calc.pow(10.0, -exponent) } else { value / calc.pow(10.0, exponent) }
    let span = calc.abs(scaled(ranges.at(axis).at(1) - ranges.at(axis).at(0)))
    let mantissa = calc.round(scaled(value), digits: calc.max(6, int(calc.ceil(-calc.log(span))) + 3))
    if mantissa == 0 { $0$ } else { $#mantissa dot 10^#exponent$ }
  }
  // Achsenzahl, wie cetz-plot sie setzt
  let tick-number(value, axis) = {
    if exponents.at(axis) != none { return power-number(value, axis) }
    let rounded = calc.round(value, digits: decimals.at(axis))
    $#if rounded == 0 { 0 } else { rounded }$
  }
  // Schritte, bei denen sich die Zahlen nicht überlappen. Muss in `context` laufen.
  let resolve-ticks() = {
    let steps = (:)
    let formats = (:)
    for (axis, length) in (x: plot-width, y: plot-height) {
      let extent(value) = {
        let size = measure(tick-number(value, axis))
        // Zwischen Zahlen mit Zehnerpotenz mehr Luft, sonst liest man sie zusammen
        if axis == "x" { size.width / 1cm + if exponents.x == none { 0 } else { 0.12 } } else { size.height / 1cm }
      }
      let tick = ticks.at(axis)
      let axis-range = ranges.at(axis)
      let format = if exponents.at(axis) == none { "float" } else { value => tick-number(value, axis) }
      if tick == auto {
        let with-data = datasets.len() > 0
        let start = if with-data or exponents.at(axis) != none { automatic-step(axis-range) } else { 1 }
        let step = fitting-step(start, axis-range, length, extent)
        tick = (step, if with-data { none } else { step / 2 })
      } else if not avoid-graphs and is-number(tick.at(0)) and tick.at(0) > 0 {
        let every = number-interval(tick.at(0), axis-range, length, extent)
        if every > 1 {
          format = value => if calc.rem(int(calc.round(value / tick.at(0))), every) == 0 { tick-number(value, axis) } else { [] }
        }
      }
      steps.insert(axis, tick)
      formats.insert(axis, format)
    }
    (steps: steps, formats: formats)
  }

  // `placed`: ausweichende Achsenzahlen aus `place-numbers`; bei `none` setzt
  // cetz-plot die Zahlen selbst.
  let picture(placed, ticks, formats) = canvas(length: 1cm, {
    draw.set-style(
      axes: (
        tick: (offset: -50%, minor-offset: -25%, minor-length: 100%),
        grid: (stroke: major-stroke, fill: none),
        minor-grid: (stroke: minor-stroke, fill: none),
        mark: (end: "straight"),
        x: (label: (anchor: "south-east", offset: -0.2)),
        y: (label: (anchor: "north-west", offset: -0.2)),
        overshoot: 8pt,
        ..if placed != none { (shared-zero: []) },
      ),
    )
    plot.plot(
      size: (plot-width, plot-height),
      name: "plot",
      axis-style: "school-book",
      x-grid: plot-grid(grids.x),
      y-grid: plot-grid(grids.y),
      x-tick-step: ticks.x.at(0),
      y-tick-step: ticks.y.at(0),
      x-minor-tick-step: ticks.x.at(1),
      y-minor-tick-step: ticks.y.at(1),
      x-decimals: decimals.x,
      y-decimals: decimals.y,
      x-label: axis-labels.x,
      y-label: axis-labels.y,
      x-min: ranges.x.at(0),
      x-max: ranges.x.at(1),
      y-min: ranges.y.at(0),
      y-max: ranges.y.at(1),
      ..if placed != none { (x-format: none, y-format: none) } else { (x-format: formats.x, y-format: formats.y) },
      {
        plot.add(
          style: (stroke: none),
          domain: (0, 5),
          x => x,
        )
        if placed != none { number-ground(placed.numbers, to-data) }
        for area in resolved-areas {
          // Nur dort füllen, wo beide Terme definiert sind
          let both(x) = if (area.lower)(x) == none or (area.upper)(x) == none { none } else { 0 }
          for segment in defined-segments(both, area.domain, calc.inf) {
            for part in sample-segment(both, segment, sample-count) {
              plot.add-fill-between(
                style: (fill: area.fill, stroke: none),
                part.map(((x, _)) => (x, (area.lower)(x))),
                part.map(((x, _)) => (x, (area.upper)(x))),
              )
            }
          }
        }
        if annotations != none and annotations != () {
          plot.annotate(annotations)
        }
        for graph in graphs {
          let graph-domain = if graph.domain != auto { graph.domain } else { ranges.x }
          for segment in defined-segments(graph.term, graph-domain, calc.abs(ranges.y.at(1) - ranges.y.at(0))) {
            for part in sample-segment(graph.term, segment, sample-count) {
              plot.add(style: (stroke: graph.stroke), part)
            }
          }
          for label in graph.labels {
            // Beschriftung nicht außerhalb des y-Bereichs setzen (sonst wächst die Grafik)
            let y-value = (graph.term)(label.x)
            if y-value == none {
              stop("Beschriftung bei `x: " + str(label.x) + "` – dort ist die Funktion nicht definiert, eine andere Stelle angeben")
            }
            y-value = calc.clamp(y-value, calc.min(..ranges.y), calc.max(..ranges.y))
            let alignment = (
              "top-left": right + bottom,
              "top-right": left + bottom,
              "bottom-left": right + top,
              "bottom-right": left + top,
            ).at(label.position)
            let dx = if label.position.ends-with("left") { -1 * label.distance } else { label.distance }
            let dy = if label.position.starts-with("top") { -1 * label.distance } else { label.distance }

            plot.annotate({
              draw.content(
                (label.x, y-value),
                angle: label.rotation,
                box(
                  width: 0mm,
                  height: 0mm,
                  align(alignment, context {
                    let body = if label.font-size != auto {
                      text(size: label.font-size, label.text-fill, label.body)
                    } else {
                      text(label.text-fill, label.body)
                    }
                    move(dx: dx, dy: dy, box(
                      fill: label.fill,
                      inset: 1mm,
                      width: measure(body).width + 2mm,
                      height: measure(body).height + 2mm,
                      body,
                    ))
                  }),
                ),
                padding: 0mm,
              )
            })
          }
        }
        for points in point-sets {
          plot.add(
            points.points,
            style: (stroke: none),
            mark: points.symbol,
            mark-style: points.style,
          )
        }
        if resolved-marks.len() > 0 {
          plot.annotate({
            for mark in resolved-marks {
              draw.mark(
                mark.at("at"),
                (rel: (0, 0.00001)),
                symbol: mark.symbol,
                stroke: mark.stroke,
                fill: mark.fill,
              )
              if mark.body != none {
                draw.content(mark.at("at"), padding: 0mm, mark-label(mark))
              }
            }
          })
        }
      },
    )
    if placed != none {
      for number in placed.numbers {
        draw.content(number.box.slice(0, 2), padding: 0mm, text(size: placed.size, number.body))
      }
    }
  })

  // Kein `return`: Es verwürfe die `show`-Regel für das Dezimalkomma.
  if not avoid-graphs { context {
    let (steps, formats) = resolve-ticks()
    picture(none, steps, formats)
  } } else { context {
    let ticks = resolve-ticks().steps
    let size = (plot-width, plot-height)
    let origin = to-canvas(calc.clamp(0, ..ranges.x.sorted()), calc.clamp(0, ..ranges.y.sorted()))
    let crossing = ranges.x.sorted().at(0) <= 0 and ranges.x.sorted().at(1) >= 0 and ranges.y.sorted().at(0) <= 0 and ranges.y.sorted().at(1) >= 0
    let segments = graphs
      .map(graph => {
        let graph-domain = if graph.domain != auto { graph.domain } else { ranges.x }
        defined-segments(graph.term, graph-domain, calc.abs(ranges.y.at(1) - ranges.y.at(0))).map(segment => (
          graph.term,
          segment,
          sample-count,
        ))
      })
      .join(())
    // Kästen, die frei bleiben: Messpunkte, Punkte samt Beschriftung, Achsennamen
    let boxes = point-sets
      .map(entry => entry.points.map(((x, y)) => (..to-canvas(x, y), 0.2, 0.2)))
      .join(())
    if boxes == none { boxes = () }
    for mark in resolved-marks {
      let (x, y) = to-canvas(..mark.at("at"))
      boxes.push((x, y, 0.2, 0.2))
      if mark.body != none {
        let extent = measure(mark.body)
        let (w, h, d) = (extent.width / 1cm, extent.height / 1cm, mark.distance.to-absolute() / 1cm)
        boxes.push((x + mark.direction.at(0) * (d + w / 2), y - mark.direction.at(1) * (d + h / 2), w, h))
      }
    }
    let y-name = measure(axis-labels.y)
    boxes.push((origin.at(0) + 0.2 + y-name.width / 2cm, plot-height + 0.3 - y-name.height / 2cm, y-name.width / 1cm, y-name.height / 1cm))
    picture(place-numbers(
      size,
      origin,
      crossing,
      major-ticks(ranges.x, ticks.x, plot-width, crossing),
      major-ticks(ranges.y, ticks.y, plot-height, crossing),
      (axis, value) => if exponents.at(axis) == none { $#calc.round(value, digits: 6)$ } else { power-number(value, axis) },
      points-near-axes(if segments == none { () } else { segments }, to-canvas, size, origin),
      boxes,
      text.size,
    ), ticks, none)
  } }
}
