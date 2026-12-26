// Höhe und Abstand in `em` richten sich nach der Schriftgröße, statt abzubrechen.
// erwartet: gleich breit: true, gleich hoch: true
#import "@schule/energy-sketch:0.0.3": energy-sketch
#set text(10pt)

#context {
  let relative = measure(energy-sketch(("A", "B"), height: 9em, gap: 1em))
  let absolute = measure(energy-sketch(("A", "B"), height: 90pt, gap: 10pt))
  [gleich breit: #(relative.width == absolute.width), gleich hoch: #(relative.height == absolute.height)]
}
