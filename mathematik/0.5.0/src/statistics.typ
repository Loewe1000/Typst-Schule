// Säulendiagramm, Baumdiagramm und Vierfeldertafel.
//
// lilaq und tdtr werden erst in der Funktion geladen: Blätter ohne Diagramm
// bauen dadurch so schnell wie vorher.
#import "internal/check.typ": fail, check-named, check-value, check-type, check-positional, show-value
#import "charts.typ": palette
#import "drawing.typ": ink, show-number

/// Setzt ein Säulendiagramm aus Paaren `(Beschriftung, Wert)`. Gezeichnet wird
/// mit dem Paket lilaq.
///
/// ```typ
/// #saeulendiagramm(
///   (("Hund", 10), ("Katze", 7), ("Fisch", none)),
///   labels: (none, [Anzahl]),
///   step: (2, 1),
/// )
/// ```
///
/// - items (array): Säulen als Array aus Paaren `(Beschriftung, Wert)`; `none` lässt den Platz frei, damit die Säule eingezeichnet werden kann; ein Array aus Werten setzt mehrere Säulen nebeneinander
/// - step (auto, int, float, array): Schrittweite der Werteachse; ein Array ist `(Hauptschritt, Nebenschritt)` und zeichnet dazwischen feine Linien
/// - max (auto, int, float): Ende der Werteachse; `auto` = der nächste Schritt über dem größten Wert, ohne Werte 10 (mit eigenem `step` fünf Schritte)
/// - labels (array): Achsenbeschriftungen `(waagerecht, senkrecht)`
/// - title (none, str, content): Überschrift
/// - labeled (bool): den Wert über jede Säule schreiben
/// - legend (none, array): Namen der Reihen bei mehreren Säulen nebeneinander
/// - accents (auto, array): Farben; bei einer Reihe je Säule, bei mehreren je Reihe; `auto` = Palette des Pakets, bei einer Reihe deren erste Farbe
/// - column-width (ratio): Breite der Säulen im Verhältnis zu ihrem Abstand; `100%` = ohne Lücke
/// - width (length): Breite der Zeichenfläche
/// - height (length): Höhe der Zeichenfläche
/// - ..deprecated (arguments): fängt falsche Namen ab, nimmt nichts an
/// -> content
#let saeulendiagramm(
  items,
  step: auto,
  max: auto,
  labels: (none, none),
  title: none,
  labeled: false,
  legend: none,
  accents: auto,
  column-width: 65%,
  width: 8cm,
  height: 5cm,
  ..deprecated,
) = {
  let stop(message) = fail("mathematik", "saeulendiagramm", message)
  let is-number(value) = type(value) in (int, float)
  check-positional(
    "mathematik",
    "saeulendiagramm",
    deprecated,
    hint: "alle Säulen in ein Array setzen: `saeulendiagramm(((\"A\", 3), (\"B\", 5)))`",
  )
  check-named(
    "mathematik",
    "saeulendiagramm",
    deprecated,
    renamed: (colors: "accents", fill: "accents", ylabel: "labels", xlabel: "labels", ymax: "max"),
    allowed: ("step", "max", "labels", "title", "labeled", "legend", "accents", "column-width", "width", "height"),
  )
  check-type("mathematik", "saeulendiagramm", "items", items, array, example: "((\"Hund\", 10), (\"Katze\", 7))")
  let rows = items.map(item => {
    let valid(value) = value == none or (is-number(value) and value >= 0)
    if type(item) == array and item.len() == 2 {
      let values = if type(item.at(1)) == array { item.at(1) } else { (item.at(1),) }
      if values.len() > 0 and values.all(valid) { return (item.at(0), values) }
    }
    stop(
      "Eintrag `"
        + show-value(item)
        + "` in `items` ist kein Paar aus Beschriftung und Wert – zum Beispiel `(\"Hund\", 10)`; Werte sind Zahlen ab 0 oder `none`",
    )
  })
  if rows.len() == 0 { stop("`items` ist leer – mindestens eine Säule angeben") }
  let series = rows.at(0).at(1).len()
  if rows.any(row => row.at(1).len() != series) { stop("alle Einträge in `items` brauchen gleich viele Werte") }
  check-type("mathematik", "saeulendiagramm", "labels", labels, array, example: "([Tier], [Anzahl])")
  if labels.len() != 2 { stop("`labels` braucht zwei Einträge: `([Tier], [Anzahl])`, `none` lässt einen weg") }
  check-type("mathematik", "saeulendiagramm", "title", title, (none, str, content))
  check-type("mathematik", "saeulendiagramm", "labeled", labeled, bool)
  check-type("mathematik", "saeulendiagramm", "legend", legend, (none, array), example: "([Mädchen], [Jungen])")
  if legend != none and legend.len() != series {
    stop("`legend` hat " + str(legend.len()) + " Einträge, jeder Eintrag in `items` aber " + str(series) + " Werte")
  }
  check-type("mathematik", "saeulendiagramm", "accents", accents, (auto, array), example: "(blue, red)")
  check-type("mathematik", "saeulendiagramm", "column-width", column-width, ratio, example: "65%")
  check-type("mathematik", "saeulendiagramm", "width", width, length, example: "8cm")
  check-type("mathematik", "saeulendiagramm", "height", height, length, example: "5cm")
  check-type("mathematik", "saeulendiagramm", "max", max, (auto, int, float))

  let largest = calc.max(0, ..rows.map(row => row.at(1).filter(value => value != none)).flatten())
  if max != auto and max <= 0 { stop("`max: " + show-value(max) + "` – eine Zahl über 0 angeben, zum Beispiel `max: 10`") }
  if max != auto and max < largest { stop("`max: " + show-value(max) + "` ist kleiner als der größte Wert " + str(largest)) }
  let (major, minor) = if type(step) == array and step.len() == 2 { step } else { (step, none) }
  if major == auto {
    // Schritt 1, 2 oder 5 mal Zehnerpotenz, höchstens etwa sechs Striche.
    // Ohne einen Wert über 0 (Diagramm zum Einzeichnen) reicht die Achse bis 10,
    // mit eigenem `step` fünf Schritte weit.
    let scale = if max != auto { max } else if largest == 0 { 10 } else { largest }
    let raw = calc.max(scale, 1e-9) / 6
    let power = calc.pow(10.0, calc.floor(calc.log(raw)))
    major = (1, 2, 5, 10).map(k => k * power).find(k => k >= raw * 0.999)
  }
  for value in (major, minor) {
    if value != none and (not is-number(value) or value <= 0) {
      stop("`step: " + show-value(step) + "` – eine Zahl über 0 oder `(Hauptschritt, Nebenschritt)` schreiben, zum Beispiel `step: (5, 1)`")
    }
  }
  let upper = if max != auto { max } else if largest == 0 { 5 * major } else { calc.ceil(largest / major - 1e-9) * major }
  if upper / (if minor == none { major } else { minor }) > 500 { stop("mehr als 500 Linien – `step` größer wählen") }
  let colors = if accents != auto { accents } else if series == 1 { (palette.at(0),) } else { palette }
  // Luft für den Wert über der höchsten Säule und für die Achsenspitze
  let limit = upper * if labeled { 1.12 } else { 1.05 }

  import "@preview/lilaq:0.7.0" as lq
  let lines(size) = range(1, int(calc.floor(upper / size + 1e-9)) + 1).map(i => calc.round(i * size, digits: 10))
  let part = column-width / 100% / series
  let bars = range(series).map(k => {
    let found = rows.enumerate().filter(((_, row)) => row.at(1).at(k) != none)
    // Auch eine Reihe ohne Werte wird gesetzt, damit sie in der Legende steht
    let xs = found.map(((i, _)) => i + (k - (series - 1) / 2) * part)
    let ys = found.map(((_, row)) => row.at(1).at(k))
    let fills = if series > 1 or found.len() == 0 { colors.at(calc.rem(k, colors.len())) } else {
      found.map(((i, _)) => colors.at(calc.rem(i, colors.len())))
    }
    let numbers = if labeled {
      xs.zip(ys).map(((x, y)) => lq.place(x, y, align: bottom, pad(bottom: 4pt, show-number(y))))
    } else { () }
    (lq.bar(xs, ys, width: part, fill: fills, stroke: 0.6pt + ink, label: if legend != none { legend.at(k) }), ..numbers)
  })
  show: lq.set-grid(stroke: none)
  show: lq.set-tick(stroke: 0.7pt + ink)
  lq.diagram(
    width: width,
    height: height,
    title: title,
    xlabel: labels.at(0),
    ylabel: labels.at(1),
    xlim: (-0.6, rows.len() - 0.4),
    ylim: (0, limit),
    legend: if legend == none { none } else { (position: left + top, dx: 100% + 3mm, stroke: none) },
    xaxis: (
      ticks: rows.enumerate().map(((i, row)) => (i, [#row.at(0)])),
      subticks: none,
      mirror: false,
      stroke: 0.8pt + ink,
    ),
    yaxis: (
      ticks: (0, ..lines(major)).map(value => (value, show-number(value))),
      subticks: none,
      mirror: false,
      stroke: 0.8pt + ink,
      tip: auto,
    ),
    ..if minor != none { (lq.hlines(..lines(minor), stroke: 0.4pt + luma(215), z-index: 0),) },
    lq.hlines(..lines(major), stroke: 0.6pt + luma(175), z-index: 0),
    ..bars.flatten(),
  )
}

#let sequence = [a *b*].func()

// Text eines Inhalts, für den Vergleich mit den Namen in `path`.
#let plain-text(body) = {
  if type(body) == str { body } else if type(body) != content { str(body) } else if body.has("text") { body.text } else if body.has("body") {
    plain-text(body.body)
  } else if body.has("children") { body.children.map(plain-text).join("") } else if body.has("child") {
    plain-text(body.child)
  } else if body.func() == math.overline { plain-text(body.body) } else if body.func() in (parbreak, linebreak) or repr(body.func()) == "space" { " " } else { "" }
}

#let is-empty(body) = {
  if body == none { return true }
  if type(body) != content { return body == "" }
  if body.func() == parbreak or repr(body.func()) == "space" { return true }
  if body.has("children") and body.func() == sequence { return body.children.all(is-empty) }
  false
}

// Hängt an einem Knoten ohne Text nur ein Ast, ist der Inhalt die Zeile selbst
// und keine Folge. tdtr nähme sie für den Text des Knotens; ein Leerzeichen
// davor macht eine Folge daraus. Gilt auf jeder Stufe.
#let with-branches(body) = {
  if type(body) != content { return body }
  let inner(content) = {
    let single = type(content) == std.content and content.func() in (list.item, terms.item)
    if single { [ ] + with-branches(content) } else { with-branches(content) }
  }
  if body.func() == list.item { list.item(inner(body.body)) } else if body.func() == terms.item {
    terms.item(body.term, inner(body.description))
  } else if body.func() == sequence { body.children.map(with-branches).join() } else { body }
}

// Baum aus der Liste: (title, children) wie in tdtr; `root` = mit `-` geschrieben.
#let read-tree(body, root: false) = {
  if body.func() != sequence { return (title: body, children: (), root: root) }
  let title = ()
  let children = ()
  for child in body.children {
    if child.func() == list.item { children.push(read-tree(child.body, root: true)) } else if child.func() == terms.item {
      children.push(read-tree(child.description))
    } else if child.func() != enum.item { title.push(child) }
  }
  (title: title.join(), children: children, root: root)
}

// `[1. Zug]` ist für Typst eine Aufzählung; gemeint ist der Text.
#let level-name(name) = {
  if type(name) == content and name.func() == enum.item { [#name.number.~#name.body] } else { name }
}

/// Setzt ein Baumdiagramm aus einer Liste. Jede Zeile nennt nach `/` die
/// Wahrscheinlichkeit am Ast und nach dem Doppelpunkt den Knoten; was weiter
/// eingerückt ist, hängt daran. Gezeichnet wird mit dem Paket tdtr.
///
/// ````typ
/// #baumdiagramm(path: ("G", "R"), levels: ([1. Zug], [2. Zug]))[
///   / $1/4$: G
///     / $1/3$: G
///     / $2/3$: R
///   / $3/4$: R
///     / $1/2$: G
///     / $1/2$: R
/// ]
/// ````
///
/// Ast und Knoten nehmen beliebigen Inhalt, auch ein Kästchen zum Ausfüllen.
/// Ein Knoten ohne Text bleibt als freier Platz stehen.
/// Eine Wurzel mit Text (zum Beispiel eine Anzahl) steht als `- 160` darüber,
/// die Äste sind dann eine Stufe eingerückt.
///
/// - path (none, array): hervorgehobener Weg: die Knoten der Reihe nach (`("G", "R")`), auch als Nummern von links (`(1, 2)`); mehrere Wege als Array aus Wegen
/// - levels (none, array): Namen der Stufen am Rand
/// - direction (str): Richtung: `"down"` = nach unten, `"right"` = nach rechts
/// - framed (bool): Kasten um jeden Knoten, für Bäume mit Anzahlen
/// - accent (color): Farbe des hervorgehobenen Wegs
/// - spacing (auto, array): Abstand der Knoten nebeneinander und der Stufen `(Knoten, Stufen)`
/// - ..deprecated (arguments): fängt falsche Namen ab, nimmt nichts an
/// - body (content): der Baum als Liste
/// -> content
#let baumdiagramm(
  path: none,
  levels: none,
  direction: "down",
  framed: false,
  accent: rgb("#C0392B"),
  spacing: auto,
  ..deprecated,
  body,
) = {
  let stop(message) = fail("mathematik", "baumdiagramm", message)
  check-positional("mathematik", "baumdiagramm", deprecated, hint: "den Baum als eine Liste in eckigen Klammern schreiben")
  check-named(
    "mathematik",
    "baumdiagramm",
    deprecated,
    renamed: (paths: "path", highlight: "path", color: "accent", stages: "levels"),
    allowed: ("path", "levels", "direction", "framed", "accent", "spacing"),
  )
  check-type("mathematik", "baumdiagramm", "path", path, (none, array), example: "(\"G\", \"R\")")
  check-type("mathematik", "baumdiagramm", "levels", levels, (none, array), example: "([1. Zug], [2. Zug])")
  check-value("mathematik", "baumdiagramm", "direction", direction, ("down", "right"))
  check-type("mathematik", "baumdiagramm", "framed", framed, bool)
  check-type("mathematik", "baumdiagramm", "accent", accent, color)
  check-type("mathematik", "baumdiagramm", "spacing", spacing, (auto, array), example: "(8mm, 12mm)")
  check-type("mathematik", "baumdiagramm", "body", body, content)

  let body = with-branches(if body.func() in (list.item, terms.item) { [ ] + body } else { body })
  let read = read-tree(body)
  if read.children.len() == 0 {
    stop("keine Äste gefunden – jede Zeile beginnt mit `/`, zum Beispiel `/ $1/4$: G`")
  }
  // Eine eigene Wurzel steht hinter `-`. Ohne sie beginnt der Baum mit einem
  // Punkt, auch wenn von dort nur ein Ast (`/`) ausgeht.
  let only = read.children.at(0)
  let has-root = read.children.len() == 1 and is-empty(read.title) and only.root and only.children.len() > 0
  let tree = if has-root { read.children.at(0) } else { read }
  let source = if has-root { body } else { [ ] + list.item(body) }

  // Hervorgehobene Knoten als Tripel (Stufe, Elternknoten, Nummer) wie in tdtr
  let marked = ()
  let paths = if path == none or path.len() == 0 { () } else if type(path.at(0)) == array { path } else { (path,) }
  for way in paths {
    // Stufe für Stufe, `row` = alle Knoten der Stufe, `at` = Platz des Wegs darin
    let row = (tree,)
    let at = 0
    for (depth, name) in way.enumerate() {
      let children = row.at(at).children
      let k = if type(name) == int { name - 1 } else {
        children.position(child => plain-text(child.title).trim() == plain-text(name).trim())
      }
      if k == none or k < 0 or k >= children.len() {
        stop(
          "`path: "
            + show-value(way)
            + "`: Der Baum hat in Stufe "
            + str(depth + 1)
            + " an dieser Stelle keinen Knoten "
            + show-value(name)
            + if children.len() > 0 { " – dort stehen " + children.map(child => "`" + plain-text(child.title).trim() + "`").join(", ") },
        )
      }
      marked.push((depth + 1, at, k))
      at = row.slice(0, at).map(node => node.children.len()).sum(default: 0) + k
      row = row.map(node => node.children).join(())
    }
  }

  import "@preview/tdtr:0.6.1": tidy-tree-graph
  let on-path(node) = (node.pos.i, node.pos.j, node.pos.k) in marked
  let place-node(pos) = if direction == "down" { (pos.x, pos.y) } else { (pos.y, pos.x) }
  let line(node) = if on-path(node) { 1.8pt + accent } else { 0.7pt + ink }
  context {
    let size = text.size
    let (beside, between) = if spacing != auto { spacing } else if direction == "down" { (1.7em, 3.4em) } else { (1.6em, 5em) }
    let (beside, between) = (beside.to-absolute(), between.to-absolute())
    // Mit Zeilenabstand gälte ein Bruch am Ast als niedriger, als er ist, und
    // der Ast liefe durch Zähler und Nenner.
    set par(leading: 0em)
    box(tidy-tree-graph(
      source,
      text-size: size,
      node-stroke: none,
      node-inset: if framed { 4pt } else { 3pt },
      spacing: if direction == "down" { (beside, between) } else { (between, beside) },
      draw-node: node => {
        let root = node.pos.i == 0 and is-empty(node.label)
        // Ohne Größe bricht tdtr ab; ein leerer Knoten ist Platz zum Ausfüllen
        let body = if is-empty(node.label) { box(width: 1.2em, height: 0.8em) } else { node.label }
        (
          pos: place-node(node.pos),
          label: if root { circle(radius: 1.4pt, fill: ink) } else if on-path(node) { text(fill: accent, body) } else { [#body] },
          ..if root { (inset: 0pt) } else if framed {
            (stroke: if on-path(node) { 1.2pt + accent } else { 0.7pt + ink }, corner-radius: 2pt, fill: white)
          },
        )
      },
      draw-edge: (from, to, label) => (
        marks: "-",
        stroke: line(to),
        label: if label == none or is-empty([#label]) { none } else if on-path(to) { text(fill: accent, label) } else { [#label] },
      ),
      additional-draw: if levels == none { (..) => () } else {
        (nodes, (node, edge)) => {
          let edge-of = calc.min(..nodes.map(n => n.pos.x)) - 1
          levels
            .enumerate()
            .filter(((i, name)) => name != none and nodes.any(n => n.pos.i == i + 1))
            .map(((i, name)) => {
              let y = nodes.find(n => n.pos.i == i + 1).pos.y
              node(
                if direction == "down" { (edge-of, y) } else { (y, edge-of) },
                text(size: 0.9em, fill: luma(80), level-name(name)),
                stroke: none,
                fill: none,
              )
            })
        }
      },
    ))
  }
}

/// Setzt eine Vierfeldertafel. Aus vier Zahlen rechnet sie die Summen selbst;
/// stehen in den Feldern Lücken oder Text, werden die Summen mit angegeben.
///
/// ```typ
/// #vierfeldertafel(
///   (12, 8),
///   (18, 62),
///   row-labels: ([krank], [gesund]),
///   column-labels: ([Test +], [Test −]),
/// )
/// ```
///
/// - ..cells (arguments): zwei Zeilen mit je zwei Einträgen, auf Wunsch mit der Zeilensumme als drittem Eintrag, dazu auf Wunsch eine dritte Zeile mit den Spaltensummen; `none` = leeres Feld
/// - row-labels (array): Namen der beiden Zeilen
/// - column-labels (array): Namen der beiden Spalten
/// - total (none, str, content): Name der Summenzeile und der Summenspalte; `none` lässt beide weg
/// - corner (none, str, content): Inhalt des Felds oben links
/// - selected (array): farbig hinterlegte Felder als Paare `(Zeile, Spalte)`, gezählt ab 1
/// - accent (color): Farbe der hinterlegten Felder
/// - column-width (length): Breite der Wertespalten
/// - height (length): Höhe der Zeilen
/// -> content
#let vierfeldertafel(
  ..cells,
  row-labels: ($A$, $overline(A)$),
  column-labels: ($B$, $overline(B)$),
  total: [gesamt],
  corner: none,
  selected: (),
  accent: rgb("#F9E3A8"),
  column-width: 2cm,
  height: 0.8cm,
) = {
  let stop(message) = fail("mathematik", "vierfeldertafel", message)
  check-named(
    "mathematik",
    "vierfeldertafel",
    cells,
    renamed: (rows: "row-labels", columns: "column-labels", sum: "total", highlight: "selected", width: "column-width"),
    allowed: ("row-labels", "column-labels", "total", "corner", "selected", "accent", "column-width", "height"),
  )
  let data = cells.pos()
  let is-number(value) = type(value) in (int, float)
  if data.len() not in (2, 3) or data.any(row => type(row) != array or row.len() not in (2, 3)) {
    stop("zwei Zeilen mit je zwei Einträgen angeben, zum Beispiel `vierfeldertafel((12, 8), (18, 62))`; Summen dürfen als dritter Eintrag und dritte Zeile folgen")
  }
  for (name, value) in ("row-labels": row-labels, "column-labels": column-labels) {
    check-type("mathematik", "vierfeldertafel", name, value, array, example: "([krank], [gesund])")
    if value.len() != 2 { stop("`" + name + "` braucht zwei Einträge") }
  }
  check-type("mathematik", "vierfeldertafel", "total", total, (none, str, content))
  check-type("mathematik", "vierfeldertafel", "corner", corner, (none, str, content))
  check-type("mathematik", "vierfeldertafel", "selected", selected, array, example: "((1, 1),)")
  check-type("mathematik", "vierfeldertafel", "accent", accent, color)
  check-type("mathematik", "vierfeldertafel", "column-width", column-width, length, example: "2cm")
  check-type("mathematik", "vierfeldertafel", "height", height, length, example: "0.8cm")

  let given = data
  if total != none {
    let sum(values) = if values.all(is-number) { values.sum() } else { none }
    data = data.map(row => if row.len() == 3 { row } else { (..row, sum(row)) })
    if data.len() == 2 { data.push(range(3).map(k => sum(data.map(row => row.at(k))))) }
    // Eine angegebene Summe, die nicht stimmt, ist fast immer ein Tippfehler
    let wrong(parts, result) = parts.all(is-number) and is-number(result) and calc.abs(parts.sum() - result) > 1e-6
    for (i, row) in data.enumerate() {
      if wrong(row.slice(0, 2), row.at(2)) {
        stop("Zeile " + str(i + 1) + ": " + str(row.at(0)) + " + " + str(row.at(1)) + " ergibt " + str(calc.round(row.at(0) + row.at(1), digits: 6)) + ", angegeben ist " + str(row.at(2)))
      }
    }
    for k in range(3) {
      let (p, q, s) = data.map(row => row.at(k))
      if wrong((p, q), s) {
        stop("Spalte " + str(k + 1) + ": " + str(p) + " + " + str(q) + " ergibt " + str(calc.round(p + q, digits: 6)) + ", angegeben ist " + str(s))
      }
    }
  } else {
    if data.len() == 3 or data.any(row => row.len() == 3) { stop("`total: none` lässt die Summen weg – dann nur zwei Zeilen mit je zwei Einträgen angeben") }
  }
  let names = row-labels + if total != none { (total,) }
  let count = if total == none { 2 } else { 3 }
  let bold-line = 1.2pt + ink
  let fine-line = 0.5pt + luma(140)
  let line(i) = if i == 0 { none } else if i == 1 or i == 3 { bold-line } else { fine-line }
  table(
    columns: (auto,) + (column-width,) * count,
    rows: height,
    align: (x, y) => if x == 0 { left + horizon } else { center + horizon },
    inset: (x: 6pt, y: 3pt),
    stroke: (x, y) => (left: line(x), top: line(y)),
    fill: (x, y) => if (y, x) in selected { accent } else if x == 0 or y == 0 { luma(238) },
    [#corner],
    ..(column-labels + if total != none { (total,) }).map(name => strong[#name]),
    ..data.enumerate().map(((i, row)) => (strong[#names.at(i)], ..row.map(value => [#show-number(value)]))).flatten(),
  )
}
