#import "@preview/cetz:0.5.2": canvas
#import "internal/check.typ": fail, check-named, check-type, check-positional, show-value
#import "internal.typ": normalize-labels, resolve-layout, resolve-style, resolve-shares, resolve-fills, energy-column

/// Zeichnet Energiekonten: je Energieform eine karierte Spalte mit Linie und Beschriftung darunter.
///
/// Das Raster jeder Spalte hat immer zehn Zeilen; Spaltenbreite, Strichstärken
/// und Schriftgröße folgen aus der Höhe. Gezeichnet wird mit CeTZ.
///
/// ```typ
/// #energy-sketch(($E_"kin"$, $E_"pot"$, $E_"ges"$), height: 5cm)
/// ```
///
/// - labels (array): Beschriftungen der Spalten, je Spalte ein Eintrag (Inhalt, Text oder `none`). Mindestens ein Eintrag.
/// - labeled (bool): Setzt die Beschriftungen unter die Spalten. Mit `false` bleiben nur die Linien stehen, etwa damit die Klasse die Energieformen selbst einträgt.
/// - height (length): Höhe des Rasters, größer als `0pt`.
/// - gutter (length): Abstand zwischen zwei Spalten, mindestens `0pt`.
/// - values (array, none): Kontostände, je Spalte ein Eintrag (Zahl von 0 bis `max` oder `none`). Die Säule wird bis `value / max` der Höhe gefüllt; das Raster bleibt sichtbar.
/// - max (int, float): Wert, der die volle Höhe füllt, größer als 0.
/// - fills (array, color, auto): Füllfarbe für alle Säulen oder je Spalte eine; `auto` ist Grau.
/// - label-size (length, auto): Schriftgröße der Beschriftung; `auto` leitet sie aus der Höhe ab.
/// - label-gap (length): Zusätzlicher Abstand zwischen Raster und Beschriftung samt Linie.
/// - line-width (ratio, auto): Länge der Schreiblinie als Anteil der Spaltenbreite; `auto` lässt an beiden Seiten einen kleinen Rand.
/// - ..unknown (arguments): Fängt unbekannte Namen ab, nimmt nichts an.
/// -> content
#let energy-sketch(
  labels,
  labeled: true,
  height: 3cm,
  gutter: 0pt,
  values: none,
  max: 10,
  fills: auto,
  label-size: auto,
  label-gap: 0pt,
  line-width: auto,
  ..unknown,
) = {
  let abort = fail.with("mm-energie", "energy-sketch")
  let check(name, value, expected, example: none) = check-type("mm-energie", "energy-sketch", name, value, expected, example: example)

  check-positional("mm-energie", "energy-sketch", unknown,
    hint: "alle Beschriftungen in ein Array schreiben: `energy-sketch((\"A\", \"B\"))`")
  check-named("mm-energie", "energy-sketch", unknown,
    allowed: ("labeled", "height", "gutter", "values", "max", "fills", "label-size", "label-gap", "line-width"))

  let labels = normalize-labels(labels)
  check("labeled", labeled, bool)
  check("height", height, length, example: "3cm")
  check("gutter", gutter, length, example: "6pt")
  check("max", max, (int, float), example: "10")
  if not max > 0 {
    abort("`max: " + show-value(max) + "` ist nicht größer als 0 – den Wert der vollen Säule angeben, zum Beispiel `10`")
  }
  let shares = resolve-shares(values, max, labels.len())
  let fills = resolve-fills(fills, labels.len())
  check("label-size", label-size, (length, auto), example: "12pt")
  check("label-gap", label-gap, length, example: "2pt")
  check("line-width", line-width, (ratio, auto), example: "80%")
  if line-width != auto and (line-width <= 0% or line-width > 100%) {
    abort("`line-width: " + show-value(line-width) + "` – einen Anteil über `0%` bis höchstens `100%` angeben, zum Beispiel `80%`")
  }

  // Längen in `em` hängen von der Schriftgröße an dieser Stelle ab.
  context {
    let size = height.to-absolute()
    let gap = gutter.to-absolute()
    let drop = label-gap.to-absolute()
    if size <= 0pt {
      abort("`height: " + show-value(height) + "` ist nicht größer als `0pt` – eine positive Länge angeben, zum Beispiel `3cm`")
    }
    for (name, given, length) in (("gutter", gutter, gap), ("label-gap", label-gap, drop)) {
      if length < 0pt {
        abort("`" + name + ": " + show-value(given) + "` ist negativ – `0pt` oder eine positive Länge angeben, zum Beispiel `6pt`")
      }
    }
    if label-size != auto and label-size.to-absolute() <= 0pt {
      abort("`label-size: " + show-value(label-size) + "` ist nicht größer als `0pt` – eine positive Länge angeben, zum Beispiel `12pt`")
    }

    let layout = resolve-layout(labels.len(), size, gutter: gap)
    layout.label-line-y -= drop
    layout.label-y -= drop
    if line-width != auto {
      layout.horizontal-margin = layout.bar-width * (1 - line-width / 100%) / 2
    }
    let style = resolve-style(layout, label-size: label-size)

    canvas({
      for (column-index, label) in labels.enumerate() {
        energy-column(
          layout,
          style,
          column-index,
          label,
          labeled: labeled,
          share: shares.at(column-index),
          fill: fills.at(column-index),
        )
      }
    })
  }
}
