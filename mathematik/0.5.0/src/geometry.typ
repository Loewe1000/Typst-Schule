// Dreiecke, rechte Winkel und Winkelbögen.
#import "@preview/cetz:0.4.2": canvas as cetz-canvas, draw, util
#import "internal/check.typ": fail, check-named, check-value, check-type, check-positional, show-value
#import "drawing.typ": (
  add, sub, scale, norm, unit-vector, middle, normal, direction-angle, is-point, show-number, full-height, label-beside,
  ink, line-stroke, hidden-stroke,
)

// Strich mit runden Ecken; nicht gesetzte Felder bleiben bei der Vorgabe.
#let stroke-with-join(value) = {
  let given = std.stroke(value)
  let fields = (join: "round")
  for (name, entry) in (paint: given.paint, thickness: given.thickness, dash: given.dash, cap: given.cap) {
    if entry != auto { fields.insert(name, entry) }
  }
  if "paint" not in fields { fields.insert("paint", ink) }
  fields
}

// Drei Punkte aus den Positionsargumenten; der Scheitel steht in der Mitte.
#let three-points(function, given) = {
  check-positional(
    "mathematik",
    function,
    given,
    min: 3,
    max: 3,
    hint: "drei Punkte angeben, der Scheitel steht in der Mitte: `" + function + "((3, 0), (0, 0), (0, 2))`",
  )
  let points = given.pos()
  for point in points {
    if not is-point(point) {
      fail("mathematik", function, "`" + show-value(point) + "` ist kein Punkt – zwei Zahlen schreiben: `(3, 0)`")
    }
  }
  points
}

/// Zeichen für den rechten Winkel, für eigene Zeichnungen in `cetz.canvas`
/// (CeTZ 0.4.2).
///
/// ```typ
/// #import "@preview/cetz:0.4.2"
/// #cetz.canvas({
///   cetz.draw.line((3, 0), (0, 0), (0, 2))
///   rechter-winkel((3, 0), (0, 0), (0, 2))
/// })
/// ```
///
/// - ..items (arguments): drei Punkte: ein Punkt auf dem ersten Schenkel, der Scheitel, ein Punkt auf dem zweiten Schenkel
/// - symbol (str): Zeichen: `"square"` = Quadrat mit Punkt, `"arc"` = Viertelkreis mit Punkt
/// - size (length): Seitenlänge des Quadrats oder Radius des Bogens
/// - stroke (length, color, stroke, dictionary): Strich; seine Farbe hat auch der Punkt
/// -> array
#let rechter-winkel(..items, symbol: "square", size: 3mm, stroke: 0.6pt) = {
  check-named(
    "mathematik",
    "rechter-winkel",
    items,
    renamed: (radius: "size", width: "size"),
    allowed: ("symbol", "size", "stroke"),
  )
  let (p, vertex, q) = three-points("rechter-winkel", items)
  check-value("mathematik", "rechter-winkel", "symbol", symbol, ("square", "arc"))
  check-type("mathematik", "rechter-winkel", "size", size, length, example: "3mm")
  check-type("mathematik", "rechter-winkel", "stroke", stroke, (length, color, std.stroke, dictionary), example: "0.6pt")
  let paint = std.stroke(stroke).paint
  if paint == auto { paint = ink }
  draw.get-ctx(ctx => {
    let d = util.resolve-number(ctx, size)
    let (u, v) = (scale(unit-vector(sub(p, vertex)), d), scale(unit-vector(sub(q, vertex)), d))
    if symbol == "square" {
      draw.line(add(vertex, u), add(add(vertex, u), v), add(vertex, v), stroke: stroke)
    } else {
      let start = direction-angle(u)
      let delta = direction-angle(v) - start
      if delta > 180deg { delta -= 360deg }
      if delta < -180deg { delta += 360deg }
      draw.arc(add(vertex, u), start: start, delta: delta, radius: d, stroke: stroke)
    }
    let k = if symbol == "square" { 0.5 } else { 0.4 }
    draw.circle(add(vertex, scale(add(u, v), k)), radius: 0.35mm, fill: paint, stroke: none)
  })
}

/// Winkelbogen mit Beschriftung, für eigene Zeichnungen in `cetz.canvas`
/// (CeTZ 0.4.2). Gezeichnet wird der Winkel bis 180°.
///
/// ```typ
/// #import "@preview/cetz:0.4.2"
/// #cetz.canvas({
///   cetz.draw.line((4, 0), (0, 0), (3, 2))
///   winkelbogen((4, 0), (0, 0), (3, 2), body: $alpha$)
/// })
/// ```
///
/// - ..items (arguments): drei Punkte: ein Punkt auf dem ersten Schenkel, der Scheitel, ein Punkt auf dem zweiten Schenkel
/// - radius (auto, length): Radius des Bogens; `auto` = so groß, dass die Beschriftung hineinpasst
/// - fill (none, color): Füllung des Winkels
/// - stroke (length, color, stroke, dictionary): Strich des Bogens
/// - body (none, content, str): Beschriftung im Winkel
/// -> array
#let winkelbogen(..items, radius: auto, fill: none, stroke: 0.6pt, body: none) = {
  check-named(
    "mathematik",
    "winkelbogen",
    items,
    renamed: (label: "body", name: "body", size: "radius"),
    allowed: ("body", "radius", "fill", "stroke"),
  )
  let (p, vertex, q) = three-points("winkelbogen", items)
  check-type("mathematik", "winkelbogen", "body", body, (content, str, none), example: "$alpha$")
  check-type("mathematik", "winkelbogen", "radius", radius, (auto, length), example: "7mm")
  check-type("mathematik", "winkelbogen", "fill", fill, (color, none))
  check-type("mathematik", "winkelbogen", "stroke", stroke, (length, color, std.stroke, dictionary), example: "0.6pt")
  draw.get-ctx(ctx => {
    let start = direction-angle(sub(p, vertex))
    let delta = direction-angle(sub(q, vertex)) - start
    if delta > 180deg { delta -= 360deg }
    if delta < -180deg { delta += 360deg }
    let half = calc.max(calc.abs(delta) / 2, 4deg)
    let body = if body != none { full-height(body) }
    let (w, h) = if body == none { (0, 0) } else { util.measure(ctx, body) }
    // Umkreis des Textes: So weit vom Scheitel weg, dass er zwischen die Schenkel passt
    let text-radius = calc.sqrt(w * w + h * h) / 2
    let mm = util.resolve-number(ctx, 1mm)
    let at = calc.max((text-radius + 0.4 * mm) / calc.sin(calc.min(half, 90deg)), text-radius + 1 * mm)
    let r = if radius != auto { util.resolve-number(ctx, radius) } else if body == none { 6 * mm } else {
      calc.max(6 * mm, at + text-radius + 0.3 * mm)
    }
    let center = if radius == auto { calc.max(at, r - text-radius - 1.2 * mm) } else if at + text-radius <= r { at } else {
      // Der Text passt nicht hinein und steht hinter dem Bogen
      calc.max(at, r + text-radius + 0.6 * mm)
    }
    let on(angle, distance) = add(vertex, (distance * calc.cos(angle), distance * calc.sin(angle)))
    draw.arc(
      on(start, r),
      start: start,
      delta: delta,
      radius: r,
      fill: fill,
      stroke: if fill == none { stroke } else { none },
      mode: if fill == none { "OPEN" } else { "PIE" },
    )
    if fill != none { draw.arc(on(start, r), start: start, delta: delta, radius: r, stroke: stroke) }
    if body != none { draw.content(on(start + delta / 2, center), padding: 0mm, body) }
  })
}

// Als Konstanten, weil die Parameter `alpha`, `beta`, `gamma` in der Funktion
// die gleichnamigen Formelzeichen überdecken.
#let corner-defaults = ($A$, $B$, $C$)
#let side-defaults = ($a$, $b$, $c$)
#let angle-defaults = ($alpha$, $beta$, $gamma$)
#let side-names = ("a", "b", "c")
#let angle-names = ("alpha", "beta", "gamma")
#let stop(message) = fail("mathematik", "dreieck", message)

// Berechnet aus drei Stücken alle Seiten und Winkel. `sides` und `angles`
// enthalten `none`, wo nichts gegeben ist; Winkel i liegt Seite i gegenüber.
#let solve-triangle(sides, angles) = {
  let known(values) = values.filter(v => v != none).len()
  let given = known(sides) + known(angles)
  if given != 3 {
    stop(
      str(given)
        + " Stücke gegeben – genau drei von `a`, `b`, `c`, `alpha`, `beta`, `gamma` angeben, zum Beispiel `a: 3, b: 4, gamma: 90deg`, oder drei Eckpunkte",
    )
  }
  if known(sides) == 0 {
    stop("drei Winkel legen die Größe nicht fest – mindestens eine Seite angeben")
  }
  let total = angles.filter(v => v != none).sum(default: 0deg)
  if total >= 180deg { stop("die Winkel ergeben zusammen " + str(calc.round(total.deg(), digits: 2)) + "° – es müssen weniger als 180° sein") }

  if known(sides) == 3 {
    let (a, b, c) = sides
    if a + b <= c or a + c <= b or b + c <= a {
      stop("aus den Seiten " + sides.map(str).join(", ") + " entsteht kein Dreieck – zwei Seiten sind zusammen immer länger als die dritte")
    }
    let at(i) = {
      let (x, y, z) = (sides.at(i), sides.at(calc.rem(i + 1, 3)), sides.at(calc.rem(i + 2, 3)))
      calc.acos(calc.clamp((y * y + z * z - x * x) / (2 * y * z), -1, 1))
    }
    return (sides, range(3).map(at))
  }
  if known(angles) == 2 {
    let missing = angles.position(v => v == none)
    angles.at(missing) = 180deg - total
    let i = sides.position(v => v != none)
    let ratio = sides.at(i) / calc.sin(angles.at(i))
    return (range(3).map(k => if k == i { sides.at(i) } else { ratio * calc.sin(angles.at(k)) }), angles)
  }
  // Zwei Seiten und ein Winkel
  let i = angles.position(v => v != none)
  let (j, k) = (calc.rem(i + 1, 3), calc.rem(i + 2, 3))
  let angle = angles.at(i)
  if sides.at(i) == none {
    let (y, z) = (sides.at(j), sides.at(k))
    sides.at(i) = calc.sqrt(y * y + z * z - 2 * y * z * calc.cos(angle))
    return solve-triangle(sides, (none, none, none))
  }
  // Der Winkel liegt einer der beiden Seiten gegenüber
  let other = if sides.at(j) != none { j } else { k }
  let last = 3 - i - other
  let (opposite, adjacent) = (sides.at(i), sides.at(other))
  let sine = adjacent * calc.sin(angle) / opposite
  if sine > 1 + 1e-9 or (opposite <= adjacent and angle >= 90deg) {
    stop("aus diesen Stücken entsteht kein Dreieck – die Seite `" + side-names.at(i) + "` ist zu kurz")
  }
  if opposite < adjacent and sine < 1 - 1e-9 {
    stop(
      "zu diesen Stücken gehören zwei Dreiecke – statt `"
        + side-names.at(other)
        + "` zum Beispiel `"
        + angle-names.at(last)
        + "` angeben oder drei Eckpunkte schreiben",
    )
  }
  angles.at(other) = calc.asin(calc.min(sine, 1))
  angles.at(last) = 180deg - angle - angles.at(other)
  sides.at(last) = opposite / calc.sin(angle) * calc.sin(angles.at(last))
  (sides, angles)
}

// Beschriftungen als Array aus drei Einträgen: `auto` = Namen, `none` = keine,
// Dictionary = nur die genannten, Array = der Reihe nach.
#let three-labels(name, value, keys, defaults) = {
  if value == none { return (none, none, none) }
  if value == auto { return defaults }
  if type(value) == dictionary {
    for key in value.keys() {
      if key not in keys {
        stop("`" + name + "`: Schlüssel `" + key + "` unbekannt – erlaubt sind " + keys.map(k => "`" + k + "`").join(", "))
      }
    }
    return keys.zip(defaults).map(((key, default)) => {
      let entry = value.at(key, default: none)
      if entry == auto { default } else { show-number(entry) }
    })
  }
  if value.len() != 3 { stop("`" + name + "` braucht drei Einträge, `none` lässt einen weg") }
  value.map(show-number)
}

/// Zeichnet ein Dreieck: aus drei Stücken (Seiten in Einheiten, Winkel in Grad)
/// oder aus drei Eckpunkten. Ein rechter Winkel wird erkannt und markiert.
///
/// ```typ
/// #dreieck(a: 3, b: 4, gamma: 90deg)
/// #dreieck(c: 5, alpha: 40deg, beta: 60deg, angles: auto)
/// #dreieck((0, 0), (5, 0), (1, 3), sides: (c: [5 cm]))
/// ```
///
/// Die Seite $c$ liegt unten, $A$, $B$, $C$ stehen gegen den Uhrzeigersinn.
///
/// - ..items (arguments): statt der Stücke drei Eckpunkte $A$, $B$, $C$
/// - a (none, int, float): Seite $a$, gegenüber von $A$
/// - b (none, int, float): Seite $b$, gegenüber von $B$
/// - c (none, int, float): Seite $c$, gegenüber von $C$
/// - alpha (none, angle): Winkel bei $A$
/// - beta (none, angle): Winkel bei $B$
/// - gamma (none, angle): Winkel bei $C$
/// - corners (auto, none, array): Namen der Ecken; `auto` = $A$, $B$, $C$
/// - sides (auto, none, array, dictionary): Beschriftung der Seiten; `auto` = $a$, $b$, $c$, ein Dictionary beschriftet nur die genannten: `(a: [3 cm], b: auto)`
/// - angles (auto, none, array, dictionary): Beschriftung der Winkel; `auto` = $alpha$, $beta$, $gamma$, ein Dictionary beschriftet nur die genannten: `(alpha: [35°])`
/// - altitudes (none, array, dictionary): Höhen einzeichnen, genannt nach ihrer Seite: `("c",)` oder mit Beschriftung `(c: $h_c$)`
/// - right-angle (none, str): Zeichen an einem rechten Winkel: `"square"`, `"arc"` oder `none`
/// - fill (none, color): Füllung des Dreiecks
/// - stroke (length, color, stroke, dictionary): Strich der Seiten
/// - rotation (angle): Drehung der Figur gegen den Uhrzeigersinn, die Beschriftung bleibt waagerecht
/// - unit (length): Länge einer Einheit
/// - canvas (bool): fertiges Bild; mit `false` nur die Zeichenbefehle für ein eigenes `cetz.canvas`
/// -> content
#let dreieck(
  ..items,
  a: none,
  b: none,
  c: none,
  alpha: none,
  beta: none,
  gamma: none,
  corners: auto,
  sides: auto,
  angles: none,
  altitudes: none,
  right-angle: "square",
  fill: none,
  stroke: 0.8pt,
  rotation: 0deg,
  unit: 1cm,
  canvas: true,
) = {
  check-named(
    "mathematik",
    "dreieck",
    items,
    renamed: (labels: "corners", names: "corners", height: "altitudes", scale: "unit"),
    allowed: (
      "a", "b", "c", "alpha", "beta", "gamma", "corners", "sides", "angles", "altitudes", "right-angle", "fill",
      "stroke", "rotation", "unit", "canvas",
    ),
  )
  for (name, value) in (a: a, b: b, c: c) {
    check-type("mathematik", "dreieck", name, value, (int, float, none), example: "3 (Einheiten, die Größe steht in `unit`)")
    if value != none and value <= 0 { stop("`" + name + ": " + show-value(value) + "` – eine Seite ist länger als 0") }
  }
  for (name, value) in (alpha: alpha, beta: beta, gamma: gamma) {
    check-type("mathematik", "dreieck", name, value, (angle, none), example: "40deg")
    if value != none and (value <= 0deg or value >= 180deg) {
      stop("`" + name + ": " + show-value(value) + "` – ein Winkel liegt zwischen 0° und 180°")
    }
  }
  check-type("mathematik", "dreieck", "corners", corners, (auto, none, array), example: "($P$, $Q$, $R$)")
  check-type("mathematik", "dreieck", "sides", sides, (auto, none, array, dictionary), example: "(a: [3 cm])")
  check-type("mathematik", "dreieck", "angles", angles, (auto, none, array, dictionary), example: "(alpha: [35°])")
  check-type("mathematik", "dreieck", "altitudes", altitudes, (none, array, dictionary), example: "(\"c\",)")
  check-value("mathematik", "dreieck", "right-angle", right-angle, (none, "square", "arc"))
  check-type("mathematik", "dreieck", "fill", fill, (color, none))
  check-type("mathematik", "dreieck", "stroke", stroke, (length, color, std.stroke, dictionary), example: "0.8pt")
  check-type("mathematik", "dreieck", "rotation", rotation, angle, example: "30deg")
  check-type("mathematik", "dreieck", "unit", unit, length, example: "1cm")
  check-type("mathematik", "dreieck", "canvas", canvas, bool)

  let pieces = ((a, b, c), (alpha, beta, gamma))
  let vertices = if items.pos().len() > 0 {
    if pieces.flatten().any(v => v != none) { stop("entweder drei Eckpunkte oder drei Stücke angeben, nicht beides") }
    check-positional("mathematik", "dreieck", items, min: 3, max: 3, hint: "die drei Ecken als Punkte: `dreieck((0, 0), (5, 0), (1, 3))`")
    for point in items.pos() {
      if not is-point(point) { stop("`" + show-value(point) + "` ist kein Punkt – zwei Zahlen schreiben: `(3, 0)`") }
    }
    items.pos()
  } else {
    let (lengths, corner-angles) = solve-triangle(..pieces)
    ((0, 0), (lengths.at(2), 0), (lengths.at(1) * calc.cos(corner-angles.at(0)), lengths.at(1) * calc.sin(corner-angles.at(0))))
  }
  if rotation != 0deg {
    vertices = vertices.map(((x, y)) => (
      x * calc.cos(rotation) - y * calc.sin(rotation),
      x * calc.sin(rotation) + y * calc.cos(rotation),
    ))
  }
  let (A, B, C) = vertices
  let area = (B.at(0) - A.at(0)) * (C.at(1) - A.at(1)) - (B.at(1) - A.at(1)) * (C.at(0) - A.at(0))
  if calc.abs(area) < 1e-9 { stop("die drei Punkte liegen auf einer Geraden") }

  let corner-labels = three-labels("corners", corners, side-names, corner-defaults)
  let side-labels = three-labels("sides", sides, side-names, side-defaults)
  let angle-labels = three-labels("angles", angles, angle-names, angle-defaults)
  let altitude-labels = if type(altitudes) == array {
    altitudes.map(name => (str(name), none)).to-dict()
  } else if altitudes == none { (:) } else { altitudes }
  for name in altitude-labels.keys() {
    if name not in side-names { stop("`altitudes`: `" + name + "` unbekannt – die Seite nennen, auf der die Höhe steht: `\"a\"`, `\"b\"` oder `\"c\"`") }
  }
  let center = scale(add(add(A, B), C), 1 / 3)
  let neighbours(i) = (vertices.at(calc.rem(i + 1, 3)), vertices.at(calc.rem(i + 2, 3)))
  let is-right(i) = {
    let (p, q) = neighbours(i)
    let (u, v) = (unit-vector(sub(p, vertices.at(i))), unit-vector(sub(q, vertices.at(i))))
    calc.abs(u.at(0) * v.at(0) + u.at(1) * v.at(1)) < 1e-4
  }

  let commands = {
    if fill != none { draw.line(A, B, C, close: true, fill: fill, stroke: none) }
    for i in range(3) {
      let (p, q) = neighbours(i)
      if right-angle != none and is-right(i) {
        rechter-winkel(p, vertices.at(i), q, symbol: right-angle, size: if right-angle == "arc" { 5mm } else { 3mm })
      } else if angle-labels.at(i) != none {
        winkelbogen(p, vertices.at(i), q, body: angle-labels.at(i))
      }
    }
    for (name, body) in altitude-labels {
      let i = side-names.position(n => n == name)
      let top = vertices.at(i)
      let (p, q) = neighbours(i)
      let d = sub(q, p)
      let t = (sub(top, p).at(0) * d.at(0) + sub(top, p).at(1) * d.at(1)) / (norm(d) * norm(d))
      let foot = add(p, scale(d, t))
      if t < 0 { draw.line(p, foot, stroke: hidden-stroke) }
      if t > 1 { draw.line(q, foot, stroke: hidden-stroke) }
      if norm(sub(foot, p)) > 1e-6 and norm(sub(foot, q)) > 1e-6 {
        draw.line(top, foot, stroke: hidden-stroke)
        if right-angle != none {
          // Auf der Seite des Fußpunkts, auf der mehr Platz ist
          let towards = if t < 0 { p } else if t > 1 { q } else if t < 0.5 { q } else { p }
          rechter-winkel(towards, foot, top, symbol: right-angle, size: 2.4mm)
        }
      }
      if body != none {
        label-beside(add(foot, scale(sub(top, foot), 0.45)), if t < 0.5 { d } else { scale(d, -1) }, body)
      }
    }
    draw.line(A, B, C, close: true, stroke: stroke-with-join(stroke))
    for i in range(3) {
      let (p, q) = neighbours(i)
      let n = normal(sub(q, p))
      let m = middle(p, q)
      if (sub(m, center).at(0) * n.at(0) + sub(m, center).at(1) * n.at(1)) < 0 { n = scale(n, -1) }
      label-beside(m, n, side-labels.at(i))
      label-beside(vertices.at(i), sub(vertices.at(i), center), corner-labels.at(i), distance: 0.9mm)
    }
  }
  if canvas { box(cetz-canvas(length: unit, commands)) } else { commands }
}
