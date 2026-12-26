// Achsenzahlen, die den Graphen ausweichen (`avoid-graphs: true` in `graphen`).
//
// cetz-plot setzt jede Zahl an eine feste Stelle neben ihren Teilstrich. Hier
// probiert jede Zahl der Reihe nach mehrere Plätze an ihrem Teilstrich und
// nimmt den ersten, an dem kein Graph, kein Punkt und keine andere Zahl liegt.
// Alle Maße in cm, Ursprung ist die linke untere Ecke des Koordinatensystems.
#import "@preview/cetz:0.4.2": draw
#import "@preview/cetz-plot:0.1.3": axes

// Weißer Grund unter den Zahlen als Eintrag für `plot.plot`: cetz-plot zeichnet
// ihn über Gitter und Achsen, aber unter die Graphen.
#let number-ground(numbers, to-data, margin: 0.04) = (
  (
    type: "number-ground",
    axes: ("x", "y"),
    style: (:),
    plot-stroke: (self, ctx) => for number in numbers {
      let (x, y, w, h) = number.box
      draw.rect(
        to-data(x - w / 2 - margin, y - h / 2 - margin),
        to-data(x + w / 2 + margin, y + h / 2 + margin),
        fill: white,
        stroke: none,
      )
    },
  ),
)

// Hauptteilstriche einer Achse: (Lage in cm, Wert), ohne die Null am Ursprung.
#let major-ticks(axis-range, step, length, skip-zero) = {
  let axis = axes.axis(
    min: axis-range.at(0),
    max: axis-range.at(1),
    ticks: (step: step.at(0), minor-step: none, format: value => value),
  )
  axes
    .compute-ticks(axis, axes.default-style-schoolbook, add-zero: not skip-zero)
    .filter(((_, _, major)) => major)
    .map(((distance, value, _)) => (distance * length, value))
}

// Punkte der Graphen in der Nähe der Achsen, höchstens `gap` cm auseinander.
// Weiter weg stehen keine Zahlen, dort wird nichts gebraucht.
#let points-near-axes(segments, to-canvas, size, origin, reach: 1.4, gap: 0.08) = {
  let (width, height) = size
  let points = ()
  for (term, domain, count) in segments {
    let previous = none
    for i in range(count + 1) {
      let x = domain.at(0) + (domain.at(1) - domain.at(0)) * i / count
      let y = term(x)
      // Definitionslücke: dort liegt kein Graph
      if y == none {
        previous = none
        continue
      }
      let point = to-canvas(x, y)
      if previous != none {
        let (a, b) = (previous, point)
        let near(k) = (
          calc.min(a.at(k), b.at(k)) < origin.at(k) + reach and calc.max(a.at(k), b.at(k)) > origin.at(k) - reach
        )
        let inside = (
          calc.min(a.at(1), b.at(1)) <= height
            and calc.max(a.at(1), b.at(1)) >= 0
            and calc.min(a.at(0), b.at(0)) <= width
            and calc.max(a.at(0), b.at(0)) >= 0
        )
        if inside and (near(0) or near(1)) {
          let length = calc.abs(b.at(0) - a.at(0)) + calc.abs(b.at(1) - a.at(1))
          let parts = calc.clamp(int(calc.ceil(length / gap)), 1, 200)
          for k in range(parts) {
            let t = k / parts
            let y-value = a.at(1) + t * (b.at(1) - a.at(1))
            if y-value > -0.5 and y-value < height + 0.5 {
              points.push((a.at(0) + t * (b.at(0) - a.at(0)), y-value))
            }
          }
          points.push(b)
        }
      }
      previous = point
    }
  }
  points
}

// Legt alle Zahlen fest. Kasten = (Mitte x, Mitte y, Breite, Höhe).
// `number(axis, value)` setzt eine Zahl der Achse `"x"` oder `"y"`.
// Ergebnis: Array aus (box, body). Muss in `context` laufen (`measure`).
#let place-numbers(size, origin, crossing, x-ticks, y-ticks, number, points, boxes, font-size) = {
  let (width, height) = size
  let (axis-x, axis-y) = origin
  let below = axis-y > 0.3 // unter der x-Achse liegt noch Gitter
  let beside = axis-x > 0.3 // links der y-Achse liegt noch Gitter
  let extent(axis, value, size) = {
    let m = measure(text(size: size, number(axis, value)))
    (m.width / 1cm, m.height / 1cm)
  }

  // Zahlen höchstens so groß, dass Nachbarn an der Achse Luft haben
  let spacing(ticks) = if ticks.len() > 1 { calc.abs(ticks.at(1).at(0) - ticks.at(0).at(0)) } else { none }
  let (x-gap, y-gap) = (spacing(x-ticks), spacing(y-ticks))
  let number-size = font-size
  if x-gap != none {
    let widest = calc.max(0.01, ..x-ticks.map(((_, value)) => extent("x", value, number-size).at(0)))
    number-size = calc.min(number-size, number-size * 0.8 * x-gap / widest)
  }
  if y-gap != none {
    number-size = calc.min(number-size, number-size * 0.75 * y-gap / extent("y", 0, number-size).at(1))
  }
  number-size = calc.max(number-size, 0.65 * font-size)
  let away = 0.12 // Abstand der Zahl von der Achse

  let collides(box, taken) = {
    let (mx, my, w, h) = box
    let (rx, ry) = (w / 2 + 0.06, h / 2 + 0.06)
    (
      points.any(p => calc.abs(p.at(0) - mx) < rx and calc.abs(p.at(1) - my) < ry)
        or taken.any(b => calc.abs(b.at(0) - mx) < (b.at(2) + w) / 2 + 0.05 and calc.abs(b.at(1) - my) < (b.at(3) + h) / 2 + 0.02)
    )
  }
  // Findet eine Zahl nirgends Platz, entfällt sie, solange an ihrer Achse noch
  // mehr als drei Zahlen übrig sind; sonst steht sie am gewohnten Platz.
  let choose(candidates, taken, optional) = {
    let free = candidates.filter(box => not collides(box, taken))
    if free.len() > 0 { free.first() } else if optional { none } else { candidates.first() }
  }

  let taken = boxes
  let numbers = ()
  let (x-left, y-left) = (x-ticks.len(), y-ticks.len())
  for (position, value) in x-ticks {
    let (w, h) = extent("x", value, number-size)
    // Bei negativen Zahlen steht die Ziffer unter dem Strich, das Minus links davon
    let mx = position - if value < 0 and beside { (w - extent("x", calc.abs(value), number-size).at(0)) / 2 } else { 0 }
    let my = axis-y - away - h / 2
    let candidates = ((mx, my, w, h),)
    if below {
      let near-y-axis = beside and calc.abs(position - axis-x) < 1.6 * calc.max(w, if x-gap == none { 0 } else { x-gap })
      let above = (mx, axis-y + away + h / 2, w, h)
      if not near-y-axis { candidates.push(above) }
      let room = calc.min(w + 0.1, if x-gap == none { 1 } else { 0.45 * x-gap })
      for d in (0.3, 0.5, 0.7) {
        for side in (-1, 1) { candidates.push((mx + side * d * room, my, w, h)) }
      }
      for d in (0.5, 0.9) { candidates.push((mx, my - d * h, w, h)) }
    }
    let box = choose(candidates, taken, below and x-left > 3)
    if box == none { x-left -= 1 } else {
      taken.push(box)
      numbers.push((box: box, body: number("x", value)))
    }
  }
  for (position, value) in y-ticks {
    let (w, h) = extent("y", value, number-size)
    let left = axis-x - away - w / 2
    let right = axis-x + away + w / 2
    let candidates = ((left, position, w, h),)
    if beside {
      candidates.push((right, position, w, h))
      for d in (0.4, 0.6, 0.8, 1.0, 1.2) {
        if y-gap == none or d * h <= 0.34 * y-gap {
          for (x, sign) in ((left, 1), (left, -1), (right, 1), (right, -1)) {
            candidates.push((x, position + sign * d * h, w, h))
          }
        }
      }
      for a in (0.15, 0.3, 0.45) {
        candidates.push((left - a, position, w, h))
        candidates.push((right + a, position, w, h))
      }
    }
    let box = choose(candidates, taken, beside and y-left > 3)
    if box == none { y-left -= 1 } else {
      taken.push(box)
      numbers.push((box: box, body: number("y", value)))
    }
  }
  if crossing {
    let (w, h) = extent("x", 0, number-size)
    let my = axis-y - away - h / 2
    let candidates = ((axis-x - away - w / 2, my, w, h),)
    if below or beside { candidates.push((axis-x + away + w / 2, my, w, h)) }
    // Die Null braucht mehr Abstand zu den Nachbarn, sonst liest man −10 oder 01.
    let wide = candidates.map(((x, y, w, h)) => (x, y, 1.6 * w, h))
    let box = choose(wide, taken, below and beside)
    if box != none {
      numbers.push((box: (box.at(0), box.at(1), w, h), body: number("x", 0)))
    }
  }
  (numbers: numbers, size: number-size)
}

// Vielfache von `step` im Bereich einer Achse.
#let tick-values(axis-range, step) = {
  let (low, high) = axis-range.sorted()
  let first = int(calc.ceil(low / step - 1e-9))
  let last = int(calc.floor(high / step + 1e-9))
  if last - first > 2000 { return none }
  range(first, last + 1).map(k => k * step)
}

// Passen die Zahlen an den Teilstrichen `values` nebeneinander? `extent` misst
// eine Zahl entlang der Achse (cm), `length` ist die Achsenlänge.
#let numbers-fit(values, step, axis-range, length, extent) = {
  if values == none { return false }
  if values.len() < 2 { return true }
  // Die breitesten Zahlen stehen an den Enden
  let probe = if values.len() > 40 { values.slice(0, 20) + values.slice(-20) } else { values }
  let widest = calc.max(..probe.map(extent))
  widest + 0.06 <= step / calc.abs(axis-range.at(1) - axis-range.at(0)) * length
}

// Kleinste Schrittweite ab `start`, bei der sich die Zahlen nicht überlappen.
#let fitting-step(start, axis-range, length, extent, factors: (1, 2, 5)) = {
  let fits(step) = numbers-fit(tick-values(axis-range, step), step, axis-range, length, extent)
  if fits(start) { return start }
  let exponent = int(calc.floor(calc.log(start) + 1e-9))
  for e in range(exponent, exponent + 12) {
    for factor in factors {
      let step = if e < 0 { factor / calc.pow(10, -e) } else { factor * calc.pow(10, e) }
      if step > start and fits(step) { return step }
    }
  }
  start
}

// Schrittweite, die cetz-plot von selbst wählt: möglichst viele, höchstens elf Abschnitte.
#let automatic-step(axis-range) = {
  let span = calc.abs(axis-range.at(1) - axis-range.at(0))
  if span == 0 { return 1 }
  let exponent = int(calc.floor(calc.log(span) - 1))
  let steps = (1, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 10).map(factor => factor * calc.pow(10.0, exponent))
  steps.find(step => span / step <= 11)
}

// Jede wievielte Zahl passt an eine Achse mit fester Schrittweite?
#let number-interval(step, axis-range, length, extent) = {
  for every in (1, 2, 5, 10, 20, 50, 100, 200, 500, 1000) {
    if numbers-fit(tick-values(axis-range, step * every), step * every, axis-range, length, extent) { return every }
  }
  1000
}
