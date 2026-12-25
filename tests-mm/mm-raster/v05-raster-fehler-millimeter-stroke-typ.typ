// mm-raster 0.5.0: stroke erwartet eine Farbe
// fehler: mm-raster.millimeter: `stroke` erwartet eine Farbe, bekam `1pt` (length) – zum Beispiel `rgb("#E0875F")`
#import "@preview/mm-raster:0.5.0": *
#millimeter(4, stroke: 1pt)
