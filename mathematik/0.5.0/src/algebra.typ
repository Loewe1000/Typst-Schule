// Äquivalenzumformungen, zeilenweise mit Rechenschritt am senkrechten Strich.
#import "internal/check.typ": fail, check-named, check-type, check-positional, show-value

#let relations = ("=", "≠", "<", ">", "≤", "≥", "≈", "⩽", "⩾", "≡", "∈", "∼", "~")
#let stop(message) = fail("mathematik", "umformung", message)

// Teilt eine Gleichung am ersten Relationszeichen: (links, Zeichen, rechts);
// ohne Relationszeichen (zum Beispiel „keine Lösung“) steht alles links.
#let split-equation(equation) = {
  let body = if type(equation) == content and equation.func() == math.equation { equation.body } else { equation }
  if type(body) == content and body.has("children") {
    let parts = body.children
    let at = parts.position(part => part.has("text") and part.text in relations)
    if at != none {
      return (parts.slice(0, at).join(), parts.at(at), parts.slice(at + 1).join())
    }
  }
  none
}

/// Setzt eine Gleichung und ihre Umformungen untereinander, am Gleichheitszeichen
/// ausgerichtet. Der Rechenschritt steht hinter einem senkrechten Strich.
///
/// ```typ
/// #umformung(
///   ($3x + 2 = 11$, $-2$),
///   ($3x = 9$, $:3$),
///   $x = 3$,
/// )
/// ```
///
/// Auch Ungleichungen gehen. Eine Zeile ohne Relationszeichen steht über die ganze Breite.
///
/// - ..items (arguments): Zeilen: eine Gleichung oder ein Paar `(Gleichung, Rechenschritt)`
/// - row-gutter (length): Abstand der Zeilen
/// - accent (color): Farbe der Rechenschritte
/// -> content
#let umformung(..items, row-gutter: 0.75em, accent: luma(70)) = {
  check-named("mathematik", "umformung", items, renamed: (gap: "row-gutter", color: "accent"), allowed: ("row-gutter", "accent"))
  check-type("mathematik", "umformung", "row-gutter", row-gutter, length, example: "0.75em")
  check-type("mathematik", "umformung", "accent", accent, color)
  if items.pos().len() == 0 {
    stop("keine Zeile gegeben – zum Beispiel `umformung(($3x = 9$, $:3$), $x = 3$)`")
  }
  let cells = ()
  for step in items.pos() {
    let (equation, operation) = if type(step) != array { (step, none) } else if step.len() == 2 { step } else {
      stop("Zeile `" + show-value(step) + "` – eine Gleichung oder ein Paar `(Gleichung, Rechenschritt)` schreiben")
    }
    if type(equation) not in (content, str) {
      stop("Zeile `" + show-value(step) + "` beginnt nicht mit einer Gleichung – zum Beispiel `($3x = 9$, $:3$)`")
    }
    let side = if operation == none { [] } else { text(fill: accent, $class("normal", |) med #operation$) }
    let parts = split-equation(equation)
    if parts == none {
      cells.push(grid.cell(colspan: 3, align: center + horizon, equation))
      cells.push(side)
    } else {
      let (left, relation, right) = parts
      cells += ($display(#left)$, $#relation$, $display(#right)$, side)
    }
  }
  // Inline-Formeln rechnen einen Teil des Zeilenabstands auf ihre Höhe an;
  // ohne ihn behalten Zeilen mit Brüchen ihren Abstand.
  set par(leading: 0em)
  grid(
    columns: 4,
    column-gutter: (0.35em, 0.35em, 1.4em),
    row-gutter: row-gutter,
    align: (right + horizon, center + horizon, left + horizon, left + horizon),
    ..cells,
  )
}
