// Funktionen für `graphen`: Terme auswerten, Definitionslücken, Schnittstellen.
//
// Typst kann einen Rechenfehler nicht abfangen. Terme im Formelsatz rechnen
// deshalb mit eigenen Fassungen von Wurzel, Logarithmus, Potenz und Division, die
// außerhalb des Definitionsbereichs NaN („keine Zahl“) liefern. NaN pflanzt sich
// durch jede Rechnung fort und kommt am Ende als `none` heraus.
#import "@preview/eqalc:0.1.3": math-to-str, get-variable
#import "internal/check.typ": fail, show-value

#let nan = float.nan
#let is-nan(value) = type(value) == float and value.is-nan()

#let safe-pow(base, exponent) = {
  if is-nan(base) or is-nan(exponent) { return nan }
  let (base, power) = (float(base), float(exponent))
  if base == 0 and power < 0 { return nan }
  if base == 0 and power == 0 { return 1.0 }
  if base < 0 and power != calc.round(power) { return nan }
  calc.pow(base, exponent)
}
#let safe-root(radicand, index) = {
  if is-nan(radicand) or index == 0 { return nan }
  if radicand < 0 and calc.rem(index, 2) == 0 { return nan }
  calc.root(float(radicand), index)
}
#let safe-ln(value) = if is-nan(value) or value <= 0 { nan } else { calc.ln(value) }
#let safe-log(value, ..args) = if is-nan(value) or value <= 0 { nan } else { calc.log(value, ..args) }
#let nonzero(value) = if value == 0 { nan } else { value }

#let safe-functions = (
  "safe-pow": safe-pow,
  "safe-root": safe-root,
  "safe-ln": safe-ln,
  "safe-log": safe-log,
  "nonzero": nonzero,
)

// Setzt jeden Nenner in `nonzero(…)`: aus `1/(x-2)` wird `1/nonzero((x-2))`.
#let guard-denominators(source) = {
  let positions = source.matches("/").map(found => found.start)
  // Von hinten nach vorn, damit die vorderen Stellen gültig bleiben
  for position in positions.rev() {
    let rest = source.slice(position + 1)
    let head = rest.match(regex("^\s*-?[A-Za-z0-9.\-]*"))
    let end = head.end
    if rest.slice(end).starts-with("(") {
      let depth = 0
      for found in rest.slice(end).matches(regex("[()]")) {
        depth += if found.text == "(" { 1 } else { -1 }
        if depth == 0 {
          end += found.end
          break
        }
      }
    }
    source = source.slice(0, position + 1) + "nonzero(" + rest.slice(0, end) + ")" + rest.slice(end)
  }
  source
}

// Ergebnis einer Funktion als Zahl; `none`, wo sie nicht definiert ist.
#let as-value(value, x) = {
  if value == none { return none }
  if type(value) == int { return value }
  if type(value) == float { return if value.is-nan() or value.is-infinite() { none } else { value } }
  if type(value) == decimal { return float(value) }
  fail(
    "mathematik",
    "graphen",
    "die Funktion liefert bei x = " + str(x) + " den Wert `" + show-value(value) + "` – eine Zahl oder, wo sie nicht definiert ist, `none` zurückgeben",
  )
}

// Macht aus Formelinhalt (`$x^2$`) eine Funktion. Ergänzt `math-to-str` um
// deutsche Schulschreibweisen: Dezimalkomma (0,5 x), Malpunkt, der weggelassen
// wird (x e^x, x(x-2), (x-1)(x+2)), und Beträge (|x|).
#let to-function(term) = {
  if type(term) != content { return x => as-value(term(x), x) }
  let source = math-to-str(term)
    .replace(regex("(\d)\s*,\s*(\d)"), m => m.captures.at(0) + "." + m.captures.at(1))
    .replace(regex("\|([^|]*)\|"), m => "calc.abs(" + m.captures.at(0) + ")")
    // math-to-str klebt Variable und Funktion zusammen: „xcalc.sin(x)“
    .replace(regex("\b([a-zA-Z])(calc\.)"), m => m.captures.at(0) + "*" + m.captures.at(1))
  // Weggelassenes Mal: einzelne Variable oder `)` vor Variable, `(` oder `calc.`
  // (zweimal, damit auch überlappende Fälle wie „x x x“ erfasst werden)
  for _ in range(2) {
    source = source.replace(
      regex("(\b[a-zA-Z]\b|\))\s*(calc\.|\(|\b[a-zA-Z]\b)"),
      m => m.captures.at(0) + "*" + m.captures.at(1),
    )
  }
  let variable = get-variable(source)
  source = guard-denominators(source).replace(regex("\bcalc\.(pow|root|ln|log)\("), m => "safe-" + m.captures.at(0) + "(")
  let evaluate = eval("(" + variable + ") => {" + source + "}", scope: safe-functions)
  x => as-value(evaluate(float(x)), x)
}

// Teilt einen Bereich in Abschnitte, auf denen die Funktion definiert ist, und
// trennt an Polstellen (Vorzeichenwechsel mit großem Sprung), damit keine
// senkrechten Verbindungslinien entstehen.
#let defined-segments(f, domain, span, count: 400) = {
  let (low, high) = domain
  let width = (high - low) / count
  // Leicht versetzt abtasten, damit z. B. x = 0 bei 1/x nicht genau getroffen wird
  let xs = range(count + 1).map(i => calc.min(low + (i + 1e-6) * width, high))
  let ys = xs.map(f)
  // Rand zwischen einer Stelle im Definitionsbereich und einer außerhalb
  let border(inside, outside) = {
    for _ in range(50) {
      let middle = (inside + outside) / 2
      if f(middle) == none { outside = middle } else { inside = middle }
    }
    inside
  }
  let segments = ()
  let start = if ys.first() == none { none } else if f(low) == none { border(xs.first(), low) } else { low }
  for i in range(count) {
    let (ya, yb) = (ys.at(i), ys.at(i + 1))
    if ya == none and yb == none { continue }
    if ya == none {
      start = border(xs.at(i + 1), xs.at(i))
    } else if yb == none {
      let end = border(xs.at(i), xs.at(i + 1))
      if end > start { segments.push((start, end)) }
      start = none
    } else if ya * yb < 0 and calc.abs(yb - ya) > 2 * span {
      // Polstelle eingrenzen
      let (a, b, fa) = (xs.at(i), xs.at(i + 1), ya)
      for _ in range(40) {
        let middle = (a + b) / 2
        let fm = f(middle)
        if fm == none { break }
        if fm * fa > 0 {
          a = middle
          fa = fm
        } else { b = middle }
      }
      if a > start { segments.push((start, a)) }
      start = b
    }
  }
  if start != none and high > start { segments.push((start, high)) }
  segments
}

// Punkte eines Abschnitts in gleichen Abständen. Eine einzelne Lücke, die
// zwischen den Abtaststellen lag, teilt ihn noch einmal.
#let sample-segment(f, segment, count) = {
  let (low, high) = segment
  let parts = ((),)
  for i in range(count) {
    let x = low + i / (count - 1) * (high - low)
    let y = f(x)
    if y == none { parts.push(()) } else { parts.last().push((x, y)) }
  }
  parts.filter(part => part.len() > 1)
}

// Alle Schnitt- und Berührstellen zweier Funktionen in einem Intervall, der
// Größe nach, als `(x: …, touching: …)`.
#let find-intersections(f, g, low, high, count: 100) = {
  let difference(x) = {
    let (a, b) = (f(x), g(x))
    if a == none or b == none { none } else { a - b }
  }
  let xs = range(count + 1).map(i => low + i / count * (high - low))
  let ds = xs.map(difference)
  let found = ()

  for i in range(count + 1) {
    let d = ds.at(i)
    if d == none { continue }
    let left = if i > 0 { ds.at(i - 1) }
    let right = if i < count { ds.at(i + 1) }
    if d == 0 {
      found.push((x: xs.at(i), touching: left != none and right != none and left * right > 0))
      continue
    }
    // Vorzeichenwechsel: Bisektion
    if right != none and d * right < 0 {
      let (a, b, da) = (xs.at(i), xs.at(i + 1), d)
      for _ in range(60) {
        let middle = (a + b) / 2
        let dm = difference(middle)
        if dm == none or dm == 0 {
          (a, b) = (middle, middle)
          break
        }
        if dm * da < 0 { b = middle } else { (a, da) = (middle, dm) }
      }
      let hit = (a + b) / 2
      let rest = difference(hit)
      // An einer Polstelle wächst der Unterschied, statt zu verschwinden
      if rest != none and calc.abs(rest) <= calc.max(calc.abs(d), calc.abs(right)) {
        found.push((x: hit, touching: false))
      }
    }
    // Berührstelle: kleinster Abstand ohne Vorzeichenwechsel, der 0 erreicht
    if (
      left != none and right != none and d * left > 0 and d * right > 0
        and calc.abs(d) <= calc.abs(left) and calc.abs(d) <= calc.abs(right)
    ) {
      let (a, b) = (xs.at(i - 1), xs.at(i + 1))
      let size(x) = { let y = difference(x); if y == none { calc.inf } else { calc.abs(y) } }
      for _ in range(100) {
        let (p, q) = (a + (b - a) / 3, b - (b - a) / 3)
        if size(p) <= size(q) { b = q } else { a = p }
      }
      let hit = (a + b) / 2
      if size(hit) <= 1e-9 * calc.max(1, calc.abs(left), calc.abs(right)) {
        found.push((x: hit, touching: true))
      }
    }
  }
  let distinct = ()
  for hit in found.sorted(key: hit => hit.x) {
    if distinct.len() == 0 or hit.x - distinct.last().x >= 0.001 { distinct.push(hit) }
  }
  distinct
}
