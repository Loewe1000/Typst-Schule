// `{}` in `filename` ist der Platz für die Fassung; ohne `{}` bleibt es ein Vorsatz.
// erwartet: Blatt \(Druck\)\.pdf Blatt \(Digital\)\.pdf Blatt \(Lösung\)\.pdf Blatt \(kurz\)\.pdf
// erwartet: brueche-druck\.pdf druck\.pdf
#import "@preview/mm-arbeitsblatt:0.5.0": internal
#let path = internal.variant-path
#("print", "digital", "solutions", "kurz").map(name => path(name, "Blatt ({})")).join(" ")

#path("print", "brueche") #path("print", none)
