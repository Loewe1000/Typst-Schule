// Schrägbilder von Quader und Pyramide, Netze von Quadern und Würfeln.
#import "@preview/cetz:0.4.2": canvas as cetz-canvas, draw
#import "internal/check.typ": fail, check-named, check-value, check-type, check-positional, show-value
#import "drawing.typ": add, sub, scale, middle, normal, show-number, label-beside, ink, hidden-stroke
#import "geometry.typ": rechter-winkel, stroke-with-join

// Schrägbild: Kanten nach hinten unter 45° auf die Hälfte verkürzt.
#let depth = 0.5 * calc.sqrt(0.5)
#let project(x, y, z) = (x + y * depth, z + y * depth)

// Maße aus den Positionsargumenten: Zahlen über 0.
#let solid-sizes(function, given, count, hint) = {
  check-positional("mathematik", function, given, min: count, max: count, hint: hint)
  for value in given.pos() {
    if type(value) not in (int, float) or value <= 0 {
      fail("mathematik", function, "`" + show-value(value) + "` ist kein Maß – Zahlen über 0 schreiben, die Größe einer Einheit steht in `unit`")
    }
  }
  given.pos()
}

// Beschriftungen als Dictionary: `auto` = Vorgaben, `none` = keine.
#let named-labels(function, value, defaults, optional: ()) = {
  if value == none { return (:) }
  if value == auto { return defaults }
  if type(value) == array {
    if value.len() > defaults.len() {
      fail("mathematik", function, "`labels` hat " + str(value.len()) + " Einträge, beschriftet werden " + defaults.keys().map(k => "`" + k + "`").join(", "))
    }
    return defaults.keys().slice(0, value.len()).zip(value.map(show-number)).to-dict()
  }
  let result = (:)
  for (key, entry) in value {
    if key not in defaults and key not in optional {
      fail(
        "mathematik",
        function,
        "`labels`: Schlüssel `" + key + "` unbekannt – erlaubt sind " + (defaults.keys() + optional).map(k => "`" + k + "`").join(", "),
      )
    }
    result.insert(key, if entry == auto { defaults.at(key, default: none) } else { show-number(entry) })
  }
  result
}

/// Zeichnet einen Quader im Schrägbild; drei gleiche Maße ergeben einen Würfel.
///
/// ```typ
/// #quader(4, 3, 2)
/// #quader(3, 3, 3, labels: (a: [3 cm]), fill: blue)
/// #quader(4, 3, 2, diagonals: ("face", "space"))
/// ```
///
/// - ..items (arguments): Breite $a$, Tiefe $b$ und Höhe $c$ in Einheiten
/// - labels (auto, none, array, dictionary): Beschriftung der Kanten; `auto` = $a$, $b$, $c$, ein Dictionary beschriftet nur die genannten: `(a: [4 cm])`
/// - corners (bool, array): Namen der Ecken: `true` = $A$ bis $H$ (Grundfläche gegen den Uhrzeigersinn, dann Deckfläche), ein Array aus acht Namen oder `false`
/// - diagonals (array): eingezeichnete Diagonalen: `"face"` (Grundfläche), `"space"` (Raumdiagonale)
/// - hidden (bool): verdeckte Kanten gestrichelt zeichnen
/// - fill (none, color): Farbe der Flächen; sie bekommen drei Helligkeiten
/// - stroke (length, color, stroke, dictionary): Strich der sichtbaren Kanten
/// - accent (color): Farbe der Diagonalen
/// - unit (length): Länge einer Einheit
/// - canvas (bool): fertiges Bild; mit `false` nur die Zeichenbefehle für ein eigenes `cetz.canvas`
/// -> content
#let quader(
  ..items,
  labels: auto,
  corners: false,
  diagonals: (),
  hidden: true,
  fill: none,
  stroke: 0.8pt,
  accent: rgb("#C0392B"),
  unit: 1cm,
  canvas: true,
) = {
  check-named(
    "mathematik",
    "quader",
    items,
    renamed: (sides: "labels", scale: "unit", color: "fill", diagonal: "diagonals"),
    allowed: ("labels", "corners", "diagonals", "hidden", "fill", "stroke", "accent", "unit", "canvas"),
  )
  let measures = solid-sizes("quader", items, 3, "Breite, Tiefe und Höhe angeben: `quader(4, 3, 2)`")
  let (a, b, c) = measures
  check-type("mathematik", "quader", "labels", labels, (auto, none, array, dictionary), example: "(a: [4 cm])")
  check-type("mathematik", "quader", "corners", corners, (bool, array))
  if type(corners) == array and corners.len() != 8 { fail("mathematik", "quader", "`corners` braucht acht Namen") }
  check-type("mathematik", "quader", "diagonals", diagonals, array, example: "(\"space\",)")
  for entry in diagonals { check-value("mathematik", "quader", "diagonals", entry, ("face", "space")) }
  check-type("mathematik", "quader", "hidden", hidden, bool)
  check-type("mathematik", "quader", "fill", fill, (color, none))
  check-type("mathematik", "quader", "stroke", stroke, (length, color, std.stroke, dictionary), example: "0.8pt")
  check-type("mathematik", "quader", "accent", accent, color)
  check-type("mathematik", "quader", "unit", unit, length, example: "1cm")
  check-type("mathematik", "quader", "canvas", canvas, bool)
  let names = named-labels("quader", labels, (a: $a$, b: $b$, c: $c$))
  let edge = stroke-with-join(stroke)
  let p = project
  // Ecken: Grundfläche vorn links beginnend, dann Deckfläche
  let vertices = (0, c).map(z => (p(0, 0, z), p(a, 0, z), p(a, b, z), p(0, b, z))).join()
  let (A, B, C, D, E, F, G, H) = vertices

  let commands = {
    if fill != none {
      draw.line(A, B, F, E, close: true, fill: fill.lighten(55%), stroke: none)
      draw.line(B, C, G, F, close: true, fill: fill.lighten(25%), stroke: none)
      draw.line(E, F, G, H, close: true, fill: fill.lighten(78%), stroke: none)
    }
    if hidden { for corner in (A, C, H) { draw.line(D, corner, stroke: hidden-stroke) } }
    if "face" in diagonals { draw.line(A, C, stroke: (paint: accent, thickness: 0.9pt, dash: "dashed")) }
    if "space" in diagonals { draw.line(A, G, stroke: (paint: accent, thickness: 1.1pt)) }
    draw.line(A, B, F, E, close: true, stroke: edge)
    draw.line(B, C, G, F, stroke: edge)
    draw.line(G, H, E, stroke: edge)
    label-beside(middle(A, B), (0, -1), names.at("a", default: none))
    label-beside(middle(B, C), (1, -1), names.at("b", default: none), distance: 0.8mm)
    label-beside(middle(A, E), (-1, 0), names.at("c", default: none))
    if corners != false {
      let shown = if corners == true { ($A$, $B$, $C$, $D$, $E$, $F$, $G$, $H$) } else { corners }
      let away = ((-1, -1), (1, -1), (1, 0), (0.9, 0.7), (-1, 0.3), (0.9, -0.7), (1, 1), (-1, 1))
      for (at, name, direction) in vertices.zip(shown, away) { label-beside(at, direction, name, distance: 0.8mm) }
    }
  }
  if canvas { box(cetz-canvas(length: unit, commands)) } else { commands }
}

/// Zeichnet das Netz eines Quaders oder eine Anordnung aus gleichen Quadraten,
/// zum Beispiel ein Würfelnetz.
///
/// ```typ
/// #netz(4, 3, 2)
/// #netz(((0, 1, 0, 0), (1, 1, 1, 1), (0, 1, 0, 0)))
/// ```
///
/// - ..items (arguments): Breite $a$, Tiefe $b$ und Höhe $c$ des Quaders in Einheiten; oder ein Array aus Zeilen mit `1` (Quadrat), `0` (frei) oder Inhalt (beschriftetes Quadrat)
/// - labels (auto, none, array, dictionary): Beschriftung der Kanten beim Quader; `auto` = $a$, $b$, $c$
/// - faces (none, array): Beschriftung der Flächen beim Quader in der Reihenfolge links, Grundfläche, rechts, Deckfläche, hinten, vorn
/// - fill (none, color): Farbe der Flächen; beim Quader haben gegenüberliegende Flächen dieselbe Helligkeit
/// - stroke (length, color, stroke, dictionary): Strich der Kanten
/// - unit (length): Länge einer Einheit
/// - canvas (bool): fertiges Bild; mit `false` nur die Zeichenbefehle für ein eigenes `cetz.canvas`
/// -> content
#let netz(
  ..items,
  labels: auto,
  faces: none,
  fill: none,
  stroke: 0.8pt,
  unit: 1cm,
  canvas: true,
) = {
  let stop(message) = fail("mathematik", "netz", message)
  check-named(
    "mathematik",
    "netz",
    items,
    renamed: (names: "faces", scale: "unit", color: "fill"),
    allowed: ("labels", "faces", "fill", "stroke", "unit", "canvas"),
  )
  check-type("mathematik", "netz", "labels", labels, (auto, none, array, dictionary), example: "(a: [4 cm])")
  check-type("mathematik", "netz", "faces", faces, (none, array), example: "([1], [2], [3], [4], [5], [6])")
  check-type("mathematik", "netz", "fill", fill, (color, none))
  check-type("mathematik", "netz", "stroke", stroke, (length, color, std.stroke, dictionary), example: "0.8pt")
  check-type("mathematik", "netz", "unit", unit, length, example: "1cm")
  check-type("mathematik", "netz", "canvas", canvas, bool)
  let edge = stroke-with-join(stroke)
  let given = items.pos()

  let commands = if given.len() == 1 and type(given.at(0)) == array {
    let rows = given.at(0)
    if rows.len() == 0 or rows.any(row => type(row) != array) {
      stop("die Quadrate als Zeilen angeben: `netz(((0, 1, 0, 0), (1, 1, 1, 1), (0, 1, 0, 0)))`")
    }
    for (i, row) in rows.enumerate() {
      for (k, cell) in row.enumerate() {
        if cell == 0 or cell == none { continue }
        if cell != 1 and type(cell) not in (content, str) {
          stop("`" + show-value(cell) + "` – ein Feld ist `1` (Quadrat), `0` (frei) oder Inhalt: `[A]`")
        }
        draw.rect((k, -i - 1), (k + 1, -i), fill: if fill != none { fill.lighten(55%) }, stroke: edge)
        if cell != 1 { draw.content((k + 0.5, -i - 0.5), padding: 0mm, [#cell]) }
      }
    }
  } else {
    let (a, b, c) = solid-sizes("netz", items, 3, "Breite, Tiefe und Höhe angeben: `netz(4, 3, 2)`, oder ein Array aus Zeilen mit `0` und `1`")
    if faces != none and faces.len() != 6 { stop("`faces` braucht sechs Einträge, `none` lässt einen weg") }
    let names = named-labels("netz", labels, (a: $a$, b: $b$, c: $c$))
    // Grundfläche a × b in der Mitte, daran links und rechts die Seiten c × b,
    // rechts außen die Deckfläche, oben und unten die Seiten a × c
    let areas = (
      ((-c, 0), (0, b), 25%),
      ((0, 0), (a, b), 78%),
      ((a, 0), (a + c, b), 25%),
      ((a + c, 0), (a + c + a, b), 78%),
      ((0, b), (a, b + c), 55%),
      ((0, -c), (a, 0), 55%),
    )
    for (i, (p, q, tone)) in areas.enumerate() {
      draw.rect(p, q, fill: if fill != none { fill.lighten(tone) }, stroke: edge)
      if faces != none and faces.at(i) != none { draw.content(middle(p, q), padding: 0mm, [#faces.at(i)]) }
    }
    label-beside((a / 2, -c), (0, -1), names.at("a", default: none))
    label-beside((-c, b / 2), (-1, 0), names.at("b", default: none))
    label-beside((a, -c / 2), (1, 0), names.at("c", default: none))
  }
  if canvas { box(cetz-canvas(length: unit, commands)) } else { commands }
}

/// Zeichnet eine gerade Pyramide mit rechteckiger Grundfläche im Schrägbild.
///
/// ```typ
/// #pyramide(4, 5)
/// #pyramide(4, 5, labels: (a: [4 cm], h: [5 cm], hs: $h_s$))
/// #pyramide(5, 3, 4)
/// ```
///
/// Eingezeichnet wird, was beschriftet ist: Höhe `h`, Seitenhöhe `hs` und halbe
/// Diagonale `d` erscheinen nur mit einem Eintrag in `labels`.
///
/// - ..items (arguments): Grundkante $a$ und Höhe $h$ in Einheiten, bei rechteckiger Grundfläche $a$, $b$ und $h$
/// - labels (auto, none, array, dictionary): Beschriftungen mit den Schlüsseln `a`, `b` (Grundkanten), `h` (Höhe), `s` (Seitenkante), `hs` (Höhe der rechten Seitenfläche), `d` (halbe Diagonale); `auto` = Grundkanten und Höhe
/// - corners (bool, array): Namen der Ecken: `true` = $A$, $B$, $C$, $D$ und $S$ für die Spitze, ein Array aus fünf Namen oder `false`
/// - hidden (bool): verdeckte Kanten gestrichelt zeichnen
/// - fill (none, color): Farbe der Flächen
/// - stroke (length, color, stroke, dictionary): Strich der sichtbaren Kanten
/// - accent (color): Farbe von Höhe, Seitenhöhe und halber Diagonale
/// - unit (length): Länge einer Einheit
/// - canvas (bool): fertiges Bild; mit `false` nur die Zeichenbefehle für ein eigenes `cetz.canvas`
/// -> content
#let pyramide(
  ..items,
  labels: auto,
  corners: false,
  hidden: true,
  fill: none,
  stroke: 0.8pt,
  accent: rgb("#C0392B"),
  unit: 1cm,
  canvas: true,
) = {
  check-named(
    "mathematik",
    "pyramide",
    items,
    renamed: (sides: "labels", scale: "unit", color: "fill"),
    allowed: ("labels", "corners", "hidden", "fill", "stroke", "accent", "unit", "canvas"),
  )
  let count = if items.pos().len() == 3 { 3 } else { 2 }
  let measures = solid-sizes("pyramide", items, count, "Grundkante und Höhe angeben: `pyramide(4, 5)`, bei rechteckiger Grundfläche `pyramide(5, 3, 4)`")
  let (a, b, h) = if count == 3 { measures } else { (measures.at(0), measures.at(0), measures.at(1)) }
  check-type("mathematik", "pyramide", "labels", labels, (auto, none, array, dictionary), example: "(a: [4 cm], h: [5 cm])")
  check-type("mathematik", "pyramide", "corners", corners, (bool, array))
  if type(corners) == array and corners.len() != 5 { fail("mathematik", "pyramide", "`corners` braucht fünf Namen") }
  check-type("mathematik", "pyramide", "hidden", hidden, bool)
  check-type("mathematik", "pyramide", "fill", fill, (color, none))
  check-type("mathematik", "pyramide", "stroke", stroke, (length, color, std.stroke, dictionary), example: "0.8pt")
  check-type("mathematik", "pyramide", "accent", accent, color)
  check-type("mathematik", "pyramide", "unit", unit, length, example: "1cm")
  check-type("mathematik", "pyramide", "canvas", canvas, bool)
  let defaults = if count == 3 { (a: $a$, b: $b$, h: $h$) } else { (a: $a$, h: $h$) }
  let names = named-labels("pyramide", labels, defaults, optional: ("b", "s", "hs", "d"))
  let edge = stroke-with-join(stroke)
  let dashed = (paint: accent, thickness: 0.9pt, dash: "dashed")
  let p = project
  let (A, B, C, D) = (p(0, 0, 0), p(a, 0, 0), p(a, b, 0), p(0, b, 0))
  let M = p(a / 2, b / 2, 0)
  let S = p(a / 2, b / 2, h)
  let foot = p(a, b / 2, 0) // Mitte der rechten Grundkante
  let label(key) = {
    let entry = names.at(key, default: none)
    if entry == none { none } else if key in ("h", "hs", "d") { text(fill: accent, entry) } else { entry }
  }

  let commands = {
    if fill != none {
      draw.line(A, B, S, close: true, fill: fill.lighten(60%), stroke: none)
      draw.line(B, C, S, close: true, fill: fill.lighten(30%), stroke: none)
    }
    if hidden { for corner in (A, C, S) { draw.line(D, corner, stroke: hidden-stroke) } }
    if "d" in names {
      draw.line(A, M, stroke: dashed)
      label-beside(middle(A, M), (0.4, -1), label("d"), distance: 0.6mm)
    }
    if "h" in names or "hs" in names { draw.line(M, S, stroke: dashed) }
    if "h" in names { label-beside(add(M, scale(sub(S, M), 0.45)), (-1, 0), label("h"), distance: 0.8mm) }
    if "hs" in names {
      draw.line(M, foot, stroke: dashed)
      draw.line(foot, S, stroke: dashed)
      rechter-winkel(foot, M, S, size: 2.4mm, stroke: 0.6pt + accent)
      label-beside(add(foot, scale(sub(S, foot), 0.3)), (1, 0.3), label("hs"), distance: 0.6mm)
    } else if "d" in names and "h" in names { rechter-winkel(A, M, S, size: 2.4mm, stroke: 0.6pt + accent) }
    if "h" in names and "hs" not in names { draw.circle(M, radius: 0.4mm, fill: accent, stroke: none) }
    draw.line(A, B, S, close: true, stroke: edge)
    draw.line(B, C, S, stroke: edge)
    label-beside(middle(A, B), (0, -1), label("a"))
    label-beside(middle(B, C), (1, -1), label("b"), distance: 0.8mm)
    label-beside(middle(C, S), normal(sub(C, S)), label("s"))
    if corners != false {
      let shown = if corners == true { ($A$, $B$, $C$, $D$, $S$) } else { corners }
      let away = ((-1, -1), (1, -1), (1, 0), (-0.9, 0.4), (0, 1))
      for (at, name, direction) in (A, B, C, D, S).zip(shown, away) { label-beside(at, direction, name, distance: 0.8mm) }
    }
  }
  if canvas { box(cetz-canvas(length: unit, commands)) } else { commands }
}
