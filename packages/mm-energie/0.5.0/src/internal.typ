#import "@preview/cetz:0.5.2": draw
#import "internal/check.typ": fail, check-type, show-value

/// Zahl der Rasterzeilen je Spalte.
#let rows = 10

/// Begrenzt eine Länge nach unten und oben.
///
/// - value (length): Ausgangswert
/// - min (length, none): Untergrenze
/// - max (length, none): Obergrenze
/// -> length
#let clamp-length(value, min: none, max: none) = {
  let at-least-min = if min != none and value < min { min } else { value }
  if max != none and at-least-min > max { max } else { at-least-min }
}

/// Prüft die Beschriftungen und gibt sie unverändert zurück.
///
/// - labels (array): Beschriftungen der Spalten
/// -> array
#let normalize-labels(labels) = {
  check-type("mm-energie", "energy-sketch", "labels", labels, array,
    example: "(\"A\", \"B\")")
  if labels.len() == 0 {
    fail("mm-energie", "energy-sketch",
      "`labels` ist leer – mindestens eine Beschriftung angeben, zum Beispiel `(\"A\", \"B\")`")
  }
  labels
}

/// Zahl der Einträge mit passendem Wort.
///
/// - count (int): Anzahl
/// - singular (str): Wort für genau einen Eintrag
/// - plural (str): Wort für alle anderen Anzahlen
/// -> str
#let counted(count, singular, plural) = str(count) + " " + if count == 1 { singular } else { plural }

/// Prüft die Kontostände und rechnet sie in Anteile der vollen Säule um.
///
/// - values (array, none): Kontostände, je Spalte eine Zahl oder `none`
/// - max (int, float): Wert der vollen Säule
/// - column-count (int): Zahl der Spalten
/// -> array
#let resolve-shares(values, max, column-count) = {
  let abort = fail.with("mm-energie", "energy-sketch")
  check-type("mm-energie", "energy-sketch", "values", values, (array, none), example: "(4, 3, 7)")
  if values == none { return (0,) * column-count }
  if values.len() != column-count {
    abort("`values` hat " + counted(values.len(), "Eintrag", "Einträge") + " bei "
      + counted(column-count, "Spalte", "Spalten") + " – je Spalte einen Wert angeben, `none` lässt eine Spalte leer")
  }
  values.map(value => {
    if value == none { return 0 }
    if type(value) not in (int, float) {
      abort("`values` enthält `" + show-value(value) + "` – je Spalte eine Zahl oder `none` angeben")
    }
    if value < 0 {
      abort("`values` enthält den negativen Wert `" + show-value(value)
        + "` – die Säulen beginnen bei 0; das Nullniveau so wählen, dass alle Werte mindestens 0 sind")
    }
    if value > max {
      abort("`values` enthält `" + show-value(value) + "`, die volle Säule ist aber `max: " + show-value(max)
        + "` – `max` mindestens so groß wie den größten Wert wählen")
    }
    value / max
  })
}

/// Prüft die Füllfarben und liefert je Spalte eine.
///
/// - fills (array, color, auto): eine Farbe für alle oder je Spalte eine; `none` und `auto` stehen für Grau
/// - column-count (int): Zahl der Spalten
/// -> array
#let resolve-fills(fills, column-count) = {
  let gray = luma(200)
  check-type("mm-energie", "energy-sketch", "fills", fills, (array, color, auto), example: "blue")
  if fills == auto { return (gray,) * column-count }
  if type(fills) == color { return (fills,) * column-count }
  if fills.len() != column-count {
    fail("mm-energie", "energy-sketch",
      "`fills` hat " + counted(fills.len(), "Eintrag", "Einträge") + " bei " + counted(column-count, "Spalte", "Spalten")
        + " – je Spalte eine Farbe angeben oder eine einzelne Farbe für alle")
  }
  fills.map(fill => {
    if fill in (none, auto) { return gray }
    if type(fill) != color {
      fail("mm-energie", "energy-sketch",
        "`fills` enthält `" + show-value(fill) + "` – je Spalte eine Farbe angeben, zum Beispiel `blue`")
    }
    fill
  })
}

/// Berechnet alle Maße des Diagramms aus Spaltenzahl und Höhe.
///
/// - column-count (int): Zahl der Spalten
/// - height (length): Höhe des Rasters
/// - gutter (length): Abstand zwischen zwei Spalten
/// - rows (int): Zahl der Rasterzeilen
/// -> dictionary
#let resolve-layout(column-count, height, gutter: 0pt, rows: rows) = {
  let vertical-step = height / rows
  let bar-width = 4 * vertical-step
  let horizontal-margin = clamp-length(
    vertical-step * 0.75,
    min: 2pt,
    max: bar-width / 3,
  )

  (
    column-count: column-count,
    rows: rows,
    height: height,
    gutter: gutter,
    column-span: bar-width + gutter,
    vertical-step: vertical-step,
    bar-width: bar-width,
    label-width: bar-width - 2 * horizontal-margin,
    label-line-y: -1.9 * vertical-step,
    label-y: -1.35 * vertical-step,
    horizontal-margin: horizontal-margin,
  )
}

/// Leitet Strichstärken und Schriftgröße aus den Maßen ab.
///
/// - layout (dictionary): Ergebnis von `resolve-layout`
/// - label-size (length, auto): Schriftgröße der Beschriftung
/// -> dictionary
#let resolve-style(layout, label-size: auto) = (
  grid-stroke: (
    paint: black.lighten(50%),
    thickness: clamp-length(layout.vertical-step * 0.08, min: 0.35pt, max: 0.5pt),
  ),
  border-stroke: (
    paint: black,
    thickness: clamp-length(layout.vertical-step * 0.18, min: 0.75pt, max: 1pt),
  ),
  baseline-stroke: (
    paint: black,
    thickness: clamp-length(layout.vertical-step * 0.35, min: 1pt, max: 2pt),
  ),
  label-size: if label-size == auto { clamp-length(layout.vertical-step * 0.95, min: 9pt, max: 16pt) } else { label-size },
)

/// Liefert die waagerechten Koordinaten einer Spalte.
///
/// - layout (dictionary): Ergebnis von `resolve-layout`
/// - column-index (int): Nummer der Spalte, ab 0
/// -> dictionary
#let column-geometry(layout, column-index) = {
  let x-start = layout.column-span * column-index
  (
    x-start: x-start,
    x-end: x-start + layout.bar-width,
    center-x: x-start + layout.bar-width / 2,
  )
}

/// Zeichnet das Raster einer Spalte.
///
/// - layout (dictionary): Ergebnis von `resolve-layout`
/// - style (dictionary): Ergebnis von `resolve-style`
/// - geometry (dictionary): Ergebnis von `column-geometry`
/// -> array
#let column-grid(layout, style, geometry) = {
  draw.set-style(stroke: style.grid-stroke)
  draw.grid(
    (geometry.x-start, 0pt),
    (geometry.x-end, layout.height),
    step: layout.vertical-step,
  )
}

/// Zeichnet den Rahmen einer Spalte.
///
/// - layout (dictionary): Ergebnis von `resolve-layout`
/// - style (dictionary): Ergebnis von `resolve-style`
/// - geometry (dictionary): Ergebnis von `column-geometry`
/// -> array
#let column-frame(layout, style, geometry) = {
  draw.set-style(stroke: style.border-stroke)
  draw.rect((geometry.x-start, 0pt), (geometry.x-end, layout.height))
}

/// Zeichnet die Linie unter einer Spalte, auf der die Beschriftung steht.
///
/// - layout (dictionary): Ergebnis von `resolve-layout`
/// - style (dictionary): Ergebnis von `resolve-style`
/// - geometry (dictionary): Ergebnis von `column-geometry`
/// -> array
#let column-label-line(layout, style, geometry) = {
  draw.set-style(stroke: style.baseline-stroke)
  draw.line(
    (geometry.x-start + layout.horizontal-margin, layout.label-line-y),
    (geometry.x-end - layout.horizontal-margin, layout.label-line-y),
  )
}

/// Setzt die Beschriftung einer Spalte.
///
/// - layout (dictionary): Ergebnis von `resolve-layout`
/// - style (dictionary): Ergebnis von `resolve-style`
/// - geometry (dictionary): Ergebnis von `column-geometry`
/// - label (content, str, none): Beschriftung
/// -> array
#let column-label(layout, style, geometry, label) = {
  let normalized-label = if label == none { [] } else { label }

  draw.content(
    (geometry.center-x, layout.label-y),
    [
      #set text(size: style.label-size, weight: "bold", bottom-edge: "descender")
      #box(width: calc.max(layout.label-width, layout.column-span - 2pt), align(center)[#normalized-label])
    ],
    anchor: "south",
  )
}

/// Zeichnet die Säule eines Kontostands oder nur ihre Oberkante.
///
/// - layout (dictionary): Ergebnis von `resolve-layout`
/// - geometry (dictionary): Ergebnis von `column-geometry`
/// - share (float): Anteil der Säule an der Rasterhöhe, 0 bis 1
/// - fill (color): Grundfarbe der Säule
/// - edge (bool): `false` zeichnet die Fläche, `true` die Oberkante
/// -> array
#let column-bar(layout, geometry, share, fill, edge: false) = {
  let top = layout.height * share
  if edge {
    draw.line((geometry.x-start, top), (geometry.x-end, top), stroke: 1.2pt + fill.darken(35%))
  } else {
    draw.rect((geometry.x-start, 0pt), (geometry.x-end, top), fill: fill.lighten(15%), stroke: none)
  }
}

/// Zeichnet eine ganze Spalte: Säule, Raster, Rahmen, Linie und Beschriftung.
///
/// - layout (dictionary): Ergebnis von `resolve-layout`
/// - style (dictionary): Ergebnis von `resolve-style`
/// - column-index (int): Nummer der Spalte, ab 0
/// - label (content, str, none): Beschriftung
/// - labeled (bool): Beschriftung setzen
/// - share (float): Anteil der Säule an der Rasterhöhe, 0 bis 1; bei 0 keine Säule
/// - fill (color): Grundfarbe der Säule
/// -> array
#let energy-column(layout, style, column-index, label, labeled: true, share: 0, fill: luma(200)) = {
  let geometry = column-geometry(layout, column-index)
  if share > 0 { column-bar(layout, geometry, share, fill) }
  column-grid(layout, style, geometry)
  // Die Oberkante liegt über dem Raster, sonst zerschnitten es die Rasterlinien.
  if share > 0 { column-bar(layout, geometry, share, fill, edge: true) }
  column-frame(layout, style, geometry)
  column-label-line(layout, style, geometry)

  if labeled {
    column-label(layout, style, geometry, label)
  }
}
