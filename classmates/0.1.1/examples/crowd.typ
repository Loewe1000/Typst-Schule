// 144 randomly combined people in the comic style. The seed is fixed, so every
// build shows the same people.
#import "../src/lib.typ": *
#set page(paper: "a4", flipped: true, margin: 8mm)
#set text(lang: "en", size: 8pt)

#let shirt-colors = (rgb("#3f6f9a"), rgb("#5a8f4e"), rgb("#c9443b"), rgb("#d9822b"), rgb("#8e4d8a"), rgb("#2f7f86"),
  rgb("#e0b23a"), rgb("#4b5563"), rgb("#b8577a"), rgb("#6b8e23"), rgb("#2e3f5c"), rgb("#a0522d"), rgb("#7a9cc6"), luma(235))

#let people(n, seed: 7) = {
  let s = seed
  let out = ()
  for i in range(n) {
    let r = ()
    for j in range(14) { s = calc.rem(s * 1103515245 + 12345, 2147483648); r.push(s / 2147483648) }
    let pick(list, x) = list.at(calc.min(list.len() - 1, int(x * list.len())))
    let age = if r.at(0) < 0.55 { "child" } else if r.at(0) < 0.88 { "adult" } else { "senior" }
    let skin = pick(range(6), r.at(1))
    let hair-choices = if age == "child" { hairstyles.filter(h => h != "bald") } else { hairstyles }
    let hair = pick(hair-choices, r.at(2))
    let hc = if age == "senior" and r.at(3) < 0.75 { pick(("grey", "white"), r.at(4)) }
      else if skin >= 4 { pick(("black", "black", "dark-brown"), r.at(4)) }
      else { pick(hair-colors.keys().filter(c => c not in ("grey", "white")), r.at(4)) }
    let top = pick(if age == "child" { ("t-shirt", "stripes", "sweater", "hoodie", "hoodie", "shirt") } else { tops }, r.at(5))
    let ex = ()
    if r.at(6) < 0.3 { ex.push(if r.at(7) < 0.8 { "glasses" } else { "sunglasses" }) }
    if age != "child" and r.at(8) < 0.35 { ex.push(pick(("beard", "mustache", "stubble"), r.at(9))) }
    if r.at(10) < 0.35 {
      let pool = ("cap", "headscarf", "headband", "bow", "headphones", "earrings", "freckles", "scarf") + (if top in ("shirt", "blazer") { ("tie", "tie") } else { () })
      let e = pick(pool, r.at(11))
      if not (e in ("headband", "bow") and hair == "bald") { ex.push(e) }
    }
    let face = if r.at(12) < 0.35 { "happy" } else { pick(expressions, r.at(12)) }
    out.push((age: age, skin: skin, hair: hair, hair-color: hc, top: top, extras: ex,
      expression: face, shirt: pick(shirt-colors, r.at(13))))
  }
  out
}

#align(center, text(12pt, weight: "bold")[144 people in the style `comic`])
#v(2mm)
#grid(columns: 18, column-gutter: 1mm, row-gutter: 1.5mm, align: center,
  ..people(144).map(p => classmate(height: 1.9cm, ..p)))
