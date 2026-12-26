// Thema "lehrbuch": eine zu volle `1fr`-Zelle wird markiert, auch wenn die Box insgesamt reicht.
// erwartet: Inhalt zu lang
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Zu voll], paper: "a6", theme: "lehrbuch", mark-overflow: true)

#topic(title: [Box])[
  #cell-rows(ratios: (1fr, 1fr))[#cell(title: [Voll])[#rect(width: 2cm, height: 6cm)]][#cell(title: [Leer])[kurz]]
]
