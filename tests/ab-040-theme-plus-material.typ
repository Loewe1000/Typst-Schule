// Theme, Kurzschreibweise und Material: kein Abbruch „pagebreaks are not allowed inside of containers“
// erwartet: MAT-EINS
// erwartet: MAT-ZWEI
// erwartet: b\) zwei
#import "@schule/arbeitsblatt:0.4.0": *
#show: arbeitsblatt.with(title: [T], theme: "klar", print: true)
#aufgabe[
  + eins #material(caption: [Q])[MAT-EINS]
  + zwei
]
#aufgabe[B #material(caption: [Q])[MAT-ZWEI]]
