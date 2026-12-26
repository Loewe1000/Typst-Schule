#set page(width: auto, height: auto, margin: 8pt, fill: white)
#import "@preview/mm-energie:0.5.0": energy-sketch

#energy-sketch(
  ($E_"kin"$, $E_"pot"$, $E_"ges"$),
  values: (4, 3, 7),
  max: 10,
  fills: (blue, red, green),
  height: 5cm,
  gutter: 6pt,
)
