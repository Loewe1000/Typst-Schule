// mm-mathe 0.5.0: Auch wenn überall Graphen liegen, bleiben an jeder Achse drei Zahlen stehen.
// erwartet: x 3, y 3
#import "/packages/mm-mathe/0.5.0/src/tick-numbers.typ": place-numbers

#let ticks = range(1, 7).map(k => (k * 1.0, k))
#let points = range(0, 141).map(i => range(0, 141).map(k => (i * 0.05, k * 0.05))).join()
#context {
  let placed = place-numbers((7, 7), (3.5, 3.5), false, ticks, ticks, (_, value) => [#value], points, (), 10pt).numbers
  let on-x = placed.filter(n => n.box.at(1) < 3.5 and n.box.at(1) > 2.9 and calc.abs(n.box.at(0) - calc.round(n.box.at(0))) < 0.01)
  [x #on-x.len(), y #(placed.len() - on-x.len())]
}
