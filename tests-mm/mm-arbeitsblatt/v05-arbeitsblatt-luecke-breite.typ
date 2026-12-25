// Lücke mit fester Breite: Blatt und Lösung gleich breit, länger bei langer Lösung.
// erwartet: fest: 85\.04
// erwartet: lang waechst: true
// erwartet: PARIS
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], solutions: "in-place", print: true, shortcodes: none)
#luecke(width: 3cm)[PARIS] #luecke(width: 3cm, accent: red)[ROM]
#context [
  fest: #calc.round(measure(luecke(width: 3cm)[Paris]).width / 1pt, digits: 2)

  lang waechst: #(measure(luecke(width: 1cm)[Donaudampfschiff]).width > 2cm)
]
