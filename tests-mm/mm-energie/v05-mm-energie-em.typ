// Längen in `em` richten sich nach der Schriftgröße; bei 10pt sind 9em gleich 90pt.
// erwartet: gleich breit: true, gleich hoch: true
#import "@preview/mm-energie:0.5.0": energy-sketch

#set text(10pt)
#context {
  let relative = measure(energy-sketch(("A", "B"), height: 9em, gutter: 1em, label-gap: 0.5em, label-size: 1.2em))
  let absolute = measure(energy-sketch(("A", "B"), height: 90pt, gutter: 10pt, label-gap: 5pt, label-size: 12pt))
  [gleich breit: #(relative.width == absolute.width), gleich hoch: #(relative.height == absolute.height)]
}
