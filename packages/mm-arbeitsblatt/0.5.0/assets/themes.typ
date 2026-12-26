// Übersicht der neun Themes für die README:
//   typst compile assets/themes.typ "assets/seite-{p}.png" --input theme=klar
// Die neun Seiten stehen danach in einem Raster (3 × 3) in themes.png.
#import "@preview/mm-arbeitsblatt:0.5.0": *

#let name = sys.inputs.at("theme", default: "klar")

#show: arbeitsblatt.with(
  title: [Einheiten],
  class: "MA-05",
  print: true,
  theme: name,
  points: "all",
  solutions: "in-place",
  page-settings: (paper: "a5"),
)

#memo[Wird die Einheit kleiner, multiplizierst du mit der Umrechnungszahl.]

#aufgabe(title: [Längen umrechnen], method: "pair")[
  + $4 "m" =$ #luecke[400] cm #erwartung(1)[400 cm] #loesung[400 cm]
  + $3 "km" =$ #luecke[3000] m #erwartung(1)[3000 m] #loesung[3000 m]
]

#tip[Theme: #raw(name)]

#aufgabe(title: [Rechnen], method: "individual")[
  Rechne in cm um: 2,5 m. #erwartung(2)[250 cm]
  #kariert(3)
]
