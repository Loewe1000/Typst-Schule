// Kreisdiagramm.
#import "@preview/cetz:0.4.2": canvas
#import "@preview/cetz-plot:0.1.3": chart
#import "rounding.typ": round-half-up
#import "internal/check.typ": fail, check-named, check-value, check-type, check-positional, show-value

// Zehn Farben für die Segmente.
#let palette = (
  rgb("#4E9DC1"), // Blau
  rgb("#E1734D"), // Orange
  rgb("#90C370"), // Grün
  rgb("#847DA7"), // Violett
  rgb("#F5C55A"), // Gelb
  rgb("#E17D9D"), // Rosa
  rgb("#5BBFB3"), // Türkis
  rgb("#D4A574"), // Sand
  rgb("#9B9B9B"), // Grau
  rgb("#B48EAD"), // Lavendel
)

// Lage der Legende → Einstellungen von cetz-plot.
#let legend-settings = (
  right: (orientation: ttb, position: "east", anchor: "west", padding: 0.5, item: (spacing: .2)),
  left: (orientation: ttb, position: "west", anchor: "east", padding: 0.5, item: (spacing: .2)),
  top: (orientation: ltr, position: "north", anchor: "south", padding: 0.5, item: (spacing: .2)),
  bottom: (orientation: ltr, position: "south", anchor: "north", padding: 0.5, item: (spacing: .2)),
)

#let stop(message) = fail("mm-mathe", "kreisdiagramm", message)

/// Setzt ein Kreisdiagramm aus Paaren `(Beschriftung, Wert)`.
///
/// ```typ
/// #kreisdiagramm(
///   (("Äpfel", 35), ("Birnen", 45), ("Kirschen", 20)),
///   legend-position: "bottom",
/// )
/// ```
///
/// - items (array): Segmente als Array aus Paaren `(Beschriftung, Wert)`; Werte ab 0, die Summe muss nicht 100 sein
/// - legend (bool): Legende zeigen
/// - legend-position (str): Lage der Legende: `"right"`, `"left"`, `"top"` oder `"bottom"`
/// - labeled (bool): jedes Segment beschriften
/// - percent (bool): den Anteil in Prozent auf das Segment schreiben, auf eine Nachkommastelle gerundet; `false` = der Wert selbst
/// - text-fill (color): Textfarbe der Werte auf den Segmenten
/// - accents (auto, array): Farben der Segmente der Reihe nach; `auto` = Palette des Pakets
/// - stroke (none, length, color, stroke, dictionary): Rand der Segmente
/// - width (length): Durchmesser des Kreises
/// - ..unknown (arguments): fängt unbekannte Namen ab, nimmt nichts an
/// -> content
#let kreisdiagramm(
  items,
  legend: true,
  legend-position: "right",
  labeled: true,
  percent: true,
  text-fill: black,
  accents: auto,
  stroke: black,
  width: 5cm,
  ..unknown,
) = {
  check-positional(
    "mm-mathe",
    "kreisdiagramm",
    unknown,
    hint: "alle Segmente in ein Array setzen: `kreisdiagramm(((\"A\", 30), (\"B\", 70)))`",
  )
  check-named(
    "mm-mathe",
    "kreisdiagramm",
    unknown,
    allowed: ("legend", "legend-position", "labeled", "percent", "text-fill", "accents", "stroke", "width"),
  )
  check-type("mm-mathe", "kreisdiagramm", "items", items, array, example: "((\"Äpfel\", 35), (\"Birnen\", 45))")
  for item in items {
    if type(item) != array or item.len() != 2 or type(item.at(1)) not in (int, float) {
      stop(
        "Eintrag `"
          + show-value(item)
          + "` in `items` ist kein Paar aus Beschriftung und Zahl – zum Beispiel `(\"Äpfel\", 35)`",
      )
    }
    if item.at(1) < 0 {
      stop("Eintrag `" + show-value(item) + "` in `items` ist negativ – ein Kreisdiagramm zeigt Anteile, alle Werte müssen mindestens 0 sein")
    }
  }
  if items.len() == 0 {
    stop("`items` ist leer – mindestens ein Paar angeben, zum Beispiel `((\"Äpfel\", 35), (\"Birnen\", 45))`")
  }
  let total = items.map(item => item.at(1)).sum()
  if total == 0 {
    stop("alle Werte in `items` sind 0 – mindestens ein Wert muss größer als 0 sein")
  }
  check-type("mm-mathe", "kreisdiagramm", "legend", legend, bool)
  check-value(
    "mm-mathe",
    "kreisdiagramm",
    "legend-position",
    legend-position,
    legend-settings.keys(),
  )
  check-type("mm-mathe", "kreisdiagramm", "labeled", labeled, bool)
  check-type("mm-mathe", "kreisdiagramm", "percent", percent, bool)
  check-type("mm-mathe", "kreisdiagramm", "text-fill", text-fill, color)
  check-type("mm-mathe", "kreisdiagramm", "accents", accents, (array, auto), example: "(blue, red, green)")
  check-type("mm-mathe", "kreisdiagramm", "stroke", stroke, (length, color, std.stroke, dictionary, none), example: "black")
  check-type("mm-mathe", "kreisdiagramm", "width", width, length, example: "5cm")
  if width.em != 0 {
    stop("`width: " + show-value(width) + "` – eine Länge ohne `em` angeben, zum Beispiel `5cm`")
  }

  // Ein Segment ohne Fläche bekommt keine Beschriftung
  let written(value) = if value == 0 { none } else {
    let shown = if percent { round-half-up(value / total * 100, 1) } else { calc.round(float(value), digits: 10) }
    text(text-fill, str(float(shown)).replace(".", ",") + if percent { "%" })
  }
  let inner-label = if not labeled {
    (content: none)
  } else {
    (content: (value, label) => written(value), radius: 130%)
  }

  canvas({
    chart.piechart(
      items,
      value-key: 1,
      label-key: 0,
      // Ohne Beschriftung setzt cetz-plot keine Legende.
      legend: if legend { legend-settings.at(legend-position) } else { (label: none) },
      stroke: stroke,
      radius: width / 2cm,
      gap: 0,
      slice-style: if accents == auto { palette } else { accents },
      inner-label: inner-label,
      outer-label: (content: none),
    )
  })
}
