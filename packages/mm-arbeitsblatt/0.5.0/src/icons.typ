// icons.typ – die Symbole der Kästen, als Pfade gezeichnet
//
// Eigene Zeichnungen auf einem Feld von 24 × 24; so braucht das Paket keine
// Symbolschrift. Aussparungen entstehen durch `evenodd`.

#let circle = "M12 1a11 11 0 1 0 0 22a11 11 0 0 0 0-22z"
#let ring(radius) = {
  let (r, d) = (str(radius), str(2 * radius))
  "M" + str(12 - radius) + " 12a" + r + " " + r + " 0 1 0 " + d + " 0a" + r + " " + r + " 0 1 0 -" + d + " 0z"
}
#let bulb = "M12 1a7.5 7.5 0 0 0-4.6 13.4c.9.7 1.4 1.6 1.4 2.6h6.4c0-1 .5-1.9 1.4-2.6A7.5 7.5 0 0 0 12 1zM8.8 18.3h6.4v1.7H8.8zM9.6 21.3h4.8a2.4 1.8 0 0 1-4.8 0z"

#let icon-paths = (
  "align-left": "M2 3h20v3H2zM2 8h13v3H2zM2 13h20v3H2zM2 18h13v3H2z",
  bell: "M12 1a1.5 1.5 0 0 0-1.5 1.5v.8A6.6 6.6 0 0 0 5.4 9.7V14l-2.2 3.2A1.1 1.1 0 0 0 4.1 19h15.8a1.1 1.1 0 0 0 .9-1.8L18.6 14V9.7a6.6 6.6 0 0 0-5.1-6.4v-.8A1.5 1.5 0 0 0 12 1zM9.2 20.4h5.6a2.8 2.6 0 0 1-5.6 0z",
  bolt: "M14.5 1L4 13.4h6.2L8.5 23L20 9.8h-6.8z",
  bullseye: ring(11) + ring(8.6) + ring(6.2) + ring(3.8) + ring(1.9),
  check: "M9.2 20.2L1.6 12.6l3-3l4.6 4.6L19.4 4l3 3z",
  "circle-check": circle + "M10.4 17.6L5.4 12.6l2.2-2.2l2.8 2.8l6-6l2.2 2.2z",
  "circle-info": circle + "M12 5a1.75 1.75 0 1 0 0 3.5a1.75 1.75 0 0 0 0-3.5zM9.4 10.2h4.1v6h1.3v2.3H9.2v-2.3h1.4v-3.7H9.4z",
  "circle-question": circle + "M7.9 9.4A4.1 4.1 0 1 1 13.4 13.2v1.5h-2.8v-2.4a1.4 1.4 0 0 1 .9-1.3l.7-.3A1.6 1.6 0 1 0 10.5 9.4zM12 16a1.6 1.6 0 1 0 0 3.2a1.6 1.6 0 0 0 0-3.2z",
  "circle-xmark": circle + "M8.4 6.2L12 9.8l3.6-3.6l2.2 2.2L14.2 12l3.6 3.6l-2.2 2.2L12 14.2l-3.6 3.6l-2.2-2.2L9.8 12L6.2 8.4z",
  "flag-checkered": "M2 1h2.4v22H2zM5.6 2.4h4.2v4h-4.2zM14 2.4h4.2v4H14zM9.8 6.4H14v4H9.8zM18.2 6.4h4.2v4h-4.2zM5.6 10.4h4.2v4h-4.2zM14 10.4h4.2v4H14z",
  flask: "M7.5 1h9v2.6h-1.4V9l6.2 10.4a2.4 2.4 0 0 1-2 3.6H4.7a2.4 2.4 0 0 1-2-3.6L8.9 9V3.6H7.5zM11.3 3.6v6.1L8.4 14.6h7.2l-2.9-4.9V3.6z",
  lightbulb: bulb,
  "pen-to-square": "M2 5h9.4v2.6H4.6v11.8h11.8v-6.8H19V22H2zM19.3 1.2l3.5 3.5L12.6 14.9l-4.6 1.1l1.1-4.6z",
  thumbtack: "M7 1.2h10v2.6h-1.3l.6 5.8c2 1 3.1 2.5 3.2 4.7h-6.2v5.5L12 22.9l-1.3-3.1v-5.5H4.5c.1-2.2 1.2-3.7 3.2-4.7l.6-5.8H7z",
  "triangle-exclamation": "M10.2 2.4a2.1 2.1 0 0 1 3.6 0l9 16a2.1 2.1 0 0 1-1.8 3.1H3a2.1 2.1 0 0 1-1.8-3.1zM10.4 7.6l.5 7.2h2.2l.5-7.2zM12 16a1.6 1.6 0 1 0 0 3.2a1.6 1.6 0 0 0 0-3.2z",
)

/// Ein Symbol in Schriftgröße und Textfarbe, mittig zur Versalhöhe. In der Zeile
/// hat es keine eigene Höhe, damit es den Zeilenabstand nicht ändert.
///
/// - name (str): Name in `icon-paths`
/// - size (length): Kantenlänge
/// - fill (auto, color): Farbe; `auto` = Textfarbe
/// - inline (bool): in der Textzeile; `false` = als Bild mit eigener Höhe
/// -> content
#let icon(name, size: 1em, fill: auto, inline: true) = context {
  let paint = if fill == auto { text.fill } else { fill }
  let drawing = std.image(
    bytes(
      "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\"><path fill-rule=\"evenodd\" fill=\""
        + (if type(paint) == color { rgb(paint).to-hex() } else { "#000000" })
        + "\" d=\""
        + icon-paths.at(name)
        + "\"/></svg>",
    ),
    format: "svg",
    width: size,
    height: size,
  )
  if inline { box(width: size, height: 0pt, place(bottom + left, dy: 0.14em, drawing)) } else { drawing }
}
