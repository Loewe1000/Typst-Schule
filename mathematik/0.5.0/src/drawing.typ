// Gemeinsame Hilfen der gezeichneten Bausteine: Vektoren, Zahlen mit
// Dezimalkomma und Beschriftungen, die nichts überdecken.
#import "@preview/cetz:0.4.2": draw, util

#let ink = luma(20)
#let line-stroke = 0.8pt + ink
#let hidden-stroke = (paint: luma(90), thickness: 0.6pt, dash: "dashed")

#let add(p, q) = (p.at(0) + q.at(0), p.at(1) + q.at(1))
#let sub(p, q) = (p.at(0) - q.at(0), p.at(1) - q.at(1))
#let scale(p, k) = (p.at(0) * k, p.at(1) * k)
#let norm(p) = calc.sqrt(p.at(0) * p.at(0) + p.at(1) * p.at(1))
#let unit-vector(p) = { let n = norm(p); if n == 0 { (0, 0) } else { scale(p, 1 / n) } }
#let middle(p, q) = scale(add(p, q), 0.5)
#let normal(p) = (-p.at(1), p.at(0))
#let direction-angle(p) = calc.atan2(p.at(0), p.at(1))

// Ist `p` ein Punkt aus zwei Zahlen?
#let is-point(p) = type(p) == array and p.len() == 2 and p.all(v => type(v) in (int, float))

// Zahl ohne Rundungsreste, als Formel mit Dezimalkomma; Inhalt bleibt, wie er ist.
#let show-number(value, digits: 6) = {
  if type(value) not in (int, float) { return value }
  let rounded = calc.round(float(value), digits: digits)
  let whole = calc.round(rounded)
  let source = if rounded == whole { str(int(whole)) } else { str(rounded).replace(".", ",") }
  let digits-only = source.replace("−", "").replace("-", "")
  // Das Komma als Text: im Formelsatz bekäme es sonst Abstand wie eine Aufzählung.
  let body = if "," in digits-only { digits-only.split(",").join($class("normal", ",")$) } else { digits-only }
  if rounded < 0 { $-#body$ } else { $#body$ }
}

// Inhalt, dessen Formeln mit ihrer vollen Höhe zählen: Typst rechnet sonst
// einen Teil des Zeilenabstands ab, und ein Bruch gälte als zu niedrig.
#let full-height(body) = {
  set par(leading: 0em)
  body
}

// Beschriftung neben `at` in Richtung `towards`: Der Abstand zählt ab dem Rand
// des Textes, damit auch lange Angaben die Figur nicht berühren.
#let label-beside(at, towards, body, distance: 1.2mm) = draw.get-ctx(ctx => {
  if body == none { return }
  let body = full-height(body)
  let d = unit-vector(towards)
  let (w, h) = util.measure(ctx, body)
  let reach = calc.abs(d.at(0)) * w / 2 + calc.abs(d.at(1)) * h / 2
  draw.content(add(at, scale(d, util.resolve-number(ctx, distance) + reach)), padding: 0mm, body)
})
