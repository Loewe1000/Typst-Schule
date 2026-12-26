// Bogen voller Farben für die Tests des Schwarz-Weiß-Modus.
#import "@preview/mm-spickzettel:0.5.0": *
#import "@preview/cetz:0.4.2"

#let bunt(theme, ..args) = {
  show: summify.with(title: [Bunt], paper: "a4", theme: theme, ..args)
  beside[
    #topic(title: [Text], accent: red, fill: orange)[
      #cell(title: [Wörter])[
        #hl(red)[Stützvektor], #text(blue)[blau], #def[Begriff][Erklärung], $arrow(n) = vec(#text(blue, $u_2 v_3$) - #text(green, $u_3 v_2$), 1/2)$
        #note(color: purple)[Hinweis] #highlight[markiert] #box(fill: aqua, inset: 1mm, stroke: 1pt + red)[Kasten]
      ]
      #section(fill: yellow)[Leiste]
      #cell[
        #table(columns: 3, fill: (x, y) => if x == y { red.lighten(60%) }, [a], [b], [c], [d], [e], [f])
        #table(columns: 2, fill: (blue, green), stroke: 1pt + red, [a], [b])
        #table(columns: 2, fill: lime, table.header(table.cell(fill: red)[K], [L]), table.cell(fill: maroon, stroke: 1pt + blue)[a], [b])
        #block(fill: teal, inset: 2mm, stroke: (left: 2pt + red))[Block]
      ]
    ]
  ][
    #set-theme(theme)
    #set-theme-overrides(colors: (primary: blue))
    #topic(title: [Bild])[
      #cell(title: [Zeichnung])[
        #cetz.canvas({
          import cetz.draw: *
          line((0, 0), (2, 1), stroke: red, fill: red, mark: (end: "straight"))
          rect((3, 0), (4, 1), fill: rgb("#FCD34D").transparentize(30%), stroke: green + 1pt)
          circle((5, .5), radius: .4, fill: purple)
          content((1, 1), text(red, $arrow(a)$))
        })
        #line(length: 2cm, stroke: blue)
        #rect(fill: red, width: 1cm) #circle(fill: blue, radius: 3mm) #ellipse(stroke: green) #square(fill: olive, size: 4mm)
        #polygon(fill: fuchsia, (0pt, 0pt), (1cm, 0pt), (0pt, 1cm))
      ]
    ]
  ]
}
