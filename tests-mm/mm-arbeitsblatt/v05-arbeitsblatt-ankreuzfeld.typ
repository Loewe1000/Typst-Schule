// Einzelnes Kästchen: gleiche Größe mit und ohne Kreuz, Farbe beim Kreuz und bei lsg.
// erwartet: gleich: true
// erwartet: WERT
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], solutions: "in-place", print: true, shortcodes: none)
Kupfer: #ankreuzfeld(true) Leiter #ankreuzfeld(false) Isolator #ankreuzfeld(true, accent: red) #lsg(accent: red)[WERT]
#context [gleich: #(measure(ankreuzfeld(true)) == measure(ankreuzfeld(false)))]
