// Every style with six people.
#import "../src/lib.typ": *
#set page(width: 21cm, height: auto, margin: 8mm)
#set text(lang: "en", size: 9pt, font: "Libertinus Serif")
#let people = (
  (hair: "long", extras: "glasses", shirt: rgb("#3f6f9a")),
  (hair: "curls", skin: 4, hair-color: "black", top: "hoodie", shirt: rgb("#5a8f4e"), expression: "laughing"),
  (hair: "braids", hair-color: "red", extras: ("freckles", "headband"), shirt: rgb("#c9443b"), expression: "surprised"),
  (age: "adult", hair: "side-part", skin: 2, extras: ("beard", "glasses"), top: "sweater", shirt: rgb("#d9822b"), expression: "smile"),
  (age: "adult", hair: "bun", hair-color: "black", skin: 3, extras: "earrings", top: "blazer", shirt: luma(70), expression: "thinking"),
  (age: "senior", hair: "bald", hair-color: "white", top: "shirt", extras: ("mustache", "tie"), shirt: rgb("#8e4d8a")),
)
#for (i, (s, d)) in styles.pairs().enumerate() {
  block(breakable: false, below: 6pt, grid(columns: (3.6cm, 1fr), align: horizon,
    [*#(i + 1). #raw("\"" + s + "\"")* \ #text(8pt, fill: luma(90), eval(d, mode: "markup"))],
    people.map(p => classmate(height: 2cm, style: s, ..p)).join(h(3pt)),
  ))
  line(length: 100%, stroke: 0.3pt + luma(200))
}
