// Theme, eine Aufgabe im Kasten und später Material auf eigener Seite: kein Abbruch.
// erwartet: MATERIALTEXT
#import "@schule/arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], theme: "klar")
#memo[#aufgabe[A]]
#aufgabe(title: [G])[x #material(caption: [M])[MATERIALTEXT]]
