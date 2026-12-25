// Bilder des Handbuchs und des README, eine Seite je Bild. Neu erzeugen: bash images.sh
#import "../../src/lib.typ": *
#import "@preview/cetz:0.5.3": canvas, draw
#set page(width: auto, height: auto, margin: 4pt)

// 1 hairstyles
#for h in hairstyles { classmate(hair: h, height: 1.6cm) }
#pagebreak()
// 2 extras
#classmate(extras: ("freckles", "bow"), hair: "braids", hair-color: "red")
#classmate(extras: ("cap", "headphones"), top: "hoodie", skin: 3, shirt: rgb("#5a8f4e"))
#classmate(extras: "headscarf", skin: 2, shirt: rgb("#8e4d8a"))
#classmate(age: "adult", hair: "side-part", extras: ("beard", "glasses"), top: "sweater")
#classmate(age: "adult", hair: "bun", top: "blazer", shirt: luma(70), extras: "earrings", skin: 4, hair-color: "black")
#classmate(age: "senior", hair: "bald", hair-color: "white", extras: ("mustache", "tie"), top: "shirt")
#pagebreak()
// 3 styles
#let p = (hair: "curls", skin: 4, hair-color: "black", top: "hoodie", shirt: rgb("#5a8f4e"))
#for s in styles.keys() { classmate(height: 1.6cm, style: s, ..p) }
#pagebreak()
// 4 scene
#canvas(length: 0.5cm, {
  draw.rect((-3, -2.2), (9, 2), fill: luma(245), stroke: 0.4pt + luma(180), radius: 0.3)
  cetz-classmate((0, 0.3), hair: "long", extras: "glasses")
  cetz-classmate((6, 0.3), hair: "spiky", hair-color: "blond", style: "storybook")
})
#pagebreak()
// 5 ages
#for a in ages { classmate(age: a, hair-color: if a == "senior" { "grey" } else { "brown" }) }
#pagebreak()
// 6 expressions
#for e in expressions { classmate(expression: e, hair: "bob", height: 1.6cm) }
