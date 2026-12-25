#import "@schule/schuldocs:0.3.1": info, show-code

= Overview

`classmates` has two functions:

- `classmate`: head and shoulders of a person, as a picture of its own
- `cetz-classmate`: the same drawing as CeTZ elements, for a drawing of your own

#show-code(```typ
#import "@preview/classmates:0.1.1": *

#for h in hairstyles { classmate(hair: h, height: 1.6cm) }
```)

#figure(image("assets/hairstyles.png", width: 100%, alt: "Twelve portraits, one for each hairstyle"), caption: [Twelve hairstyles])

= Parameters

#table(columns: (auto, 1fr), stroke: 0.4pt + luma(200), align: left,
  table.header([*Parameter*], [*Values*]),
  [`age`], [`"child"` (default), `"adult"`, `"senior"` (with wrinkles)],
  [`expression`], [`"happy"` (default), `"smile"`, `"laughing"`, `"wink"`, `"neutral"`, `"surprised"`, `"thinking"`, `"sad"`, `"skeptical"`, `"angry"`],
  [`hair`], [`"short"` (default), `"side-part"`, `"buzz"`, `"spiky"`, `"curls"`, `"afro"`, `"long"`, `"bob"`, `"braids"`, `"ponytail"`, `"bun"`, `"bald"`],
  [`hair-color`], [`"brown"` (default), `"dark-brown"`, `"light-brown"`, `"black"`, `"blond"`, `"dark-blond"`, `"red"`, `"auburn"`, `"grey"`, `"white"` or a colour],
  [`skin`], [`0` (very light) to `5` (very dark), default `1`, or a colour],
  [`eyes`], [`auto` (default: blue with blond hair, green with red hair, otherwise brown), `"brown"`, `"blue"`, `"green"`, `"grey"`, `"hazel"` or a colour],
  [`shirt`], [colour of the top; with `"blazer"` the colour of the jacket],
  [`top`], [`"t-shirt"` (default), `"stripes"`, `"sweater"`, `"hoodie"`, `"shirt"`, `"blazer"`],
  [`extras`], [`none` (default) or one or more of `"glasses"`, `"sunglasses"`, `"cap"`, `"headscarf"`, `"headband"`, `"bow"`, `"headphones"`, `"earrings"`, `"freckles"`, `"beard"`, `"mustache"`, `"stubble"`, `"scarf"`, `"tie"`],
  [`style`], [`"comic"` (default), `"storybook"`, `"watercolor"`, `"greyscale"`],
  [`height`], [only `classmate`: height of the frame, default `2cm`. Portraits of the same height share one scale, whatever the hair or age.],
  [`scale`], [only `cetz-classmate`: scale factor, default `1` (about 2.75 units high)],
)

The values are also available as constants: `hairstyles`, `extra-names`,
`tops`, `expressions`, `ages`, `styles`, `hair-colors`, `eye-colors`,
`skin-tones`.

== Age and expression

#show-code(```typ
#for a in ages { classmate(age: a, hair-color: if a == "senior" { "grey" } else { "brown" }) }
#for e in expressions { classmate(expression: e, hair: "bob", height: 1.6cm) }
```)

#figure(image("assets/ages.png", width: 45%, alt: "A child, an adult and a senior"), caption: [Child, adult, senior])
#figure(image("assets/expressions.png", width: 100%, alt: "Ten portraits showing the ten facial expressions"), caption: [Ten expressions])

== Extras, clothes, skin tones

#show-code(```typ
#classmate(extras: ("freckles", "bow"), hair: "braids", hair-color: "red")
#classmate(extras: ("cap", "headphones"), top: "hoodie", skin: 3, shirt: rgb("#5a8f4e"))
#classmate(extras: "headscarf", skin: 2, shirt: rgb("#8e4d8a"))
#classmate(age: "adult", hair: "side-part", extras: ("beard", "glasses"), top: "sweater")
#classmate(age: "adult", hair: "bun", top: "blazer", shirt: luma(70), extras: "earrings", skin: 4, hair-color: "black")
#classmate(age: "senior", hair: "bald", hair-color: "white", extras: ("mustache", "tie"), top: "shirt")
```)

#figure(image("assets/extras.png", width: 100%, alt: "Six people with different extras, clothes and skin tones"), caption: [Extras, clothes, skin tones])

Extras that do not fit together are left out: a `"bow"` or a `"headband"`
is not drawn with `"cap"`, `"headscarf"` or `"bald"`.

= Styles

All styles are made from the same drawing, so a person stays recognisable in
every style.

#table(columns: (auto, 1fr), stroke: 0.4pt + luma(200), align: left,
  table.header([*Style*], [*Look*]),
  [`"comic"`], [bold navy outline, full colours (default)],
  [`"storybook"`], [outline in a darker shade of each colour, soft gradients],
  [`"watercolor"`], [light centre, darker edge, delicate outline],
  [`"greyscale"`], [shades of grey like a pencil drawing, for black-and-white copies],
)

#show-code(```typ
#let p = (hair: "curls", skin: 4, hair-color: "black", top: "hoodie")
#for s in styles.keys() { classmate(height: 1.6cm, style: s, ..p) }
```)

#figure(image("assets/styles.png", width: 100%, alt: "One person in all four styles"), caption: [One person in all four styles])

= A fixed cast

When the same people appear across several documents, define them once and
spread them with `..`. The expression is added per picture:

```typ
#let cast = (
  emil: (hair: "short", top: "hoodie"),
  aylin: (hair: "long", hair-color: "black", skin: 2, extras: "headband"),
  ms-berg: (age: "adult", hair: "bob", top: "blazer", extras: "glasses"),
)

#classmate(..cast.aylin, expression: "thinking")
```

= In your own drawings

`cetz-classmate` returns CeTZ elements. The optional first argument is the centre
of the face, `scale` enlarges.

#show-code(```typ
#import "@preview/cetz:0.5.3": canvas, draw
#import "@preview/classmates:0.1.1": cetz-classmate

#canvas(length: 0.5cm, {
  draw.rect((-3, -2.2), (9, 2), fill: luma(245), stroke: 0.4pt + luma(180), radius: 0.3)
  cetz-classmate((0, 0.3), hair: "long", extras: "glasses")
  cetz-classmate((6, 0.3), hair: "spiky", hair-color: "blond", style: "storybook")
})
```)

#figure(image("assets/scene.png", width: 50%, alt: "Two portraits inside a CeTZ drawing"), caption: [Two portraits in one drawing])

#info[`classmates` uses CeTZ 0.4.2. A `canvas` from that version accepts the
elements.]

= Error messages

Every argument is checked. A typo gets a suggestion:

```
classmates.classmate: `hair: "lnog"` is not a valid value – did you mean `"long"`? allowed: …
classmates.classmate: unknown parameter `hari` – did you mean `hair`?
```
