// Theme "skizze": Kopf mit Fachzeile, Aufgabenkopf, Teilaufgabe, Lösung, Kasten, Material.
// erwartet: [Mm] ?[Aa] ?[Tt] ?[Hh] ?[Ee] ?[Mm] ?[Aa] ?[Tt] ?[Ii] ?[Kk]
// erwartet: (Gr(ö)+ßen|GRÖẞEN)
// erwartet: (Lä ?ngen umrechnen|LÄNGEN UMRECHNEN)
// erwartet: a\) +Rechne
// erwartet: L(ö)+sung a\)
// erwartet: [Mm] ?[Ee] ?[Rr] ?[Kk] ?[Ee]
// erwartet: (Material zu Aufgabe 1|MATERIAL ZU AUFGABE 1)
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [Größen], class: "MA-05", theme: "skizze", print: true, solutions: "in-place", points: "all", copyright-url: "https://example.org")
#aufgabe(title: [Längen umrechnen], method: "pair")[
  + Rechne um. #loesung[400 cm] #erwartung(2)[richtig]
  #material(caption: [Tabelle])[Daten]
]
#aufgabe[Ohne Titel, mit hängender Marke.]
#memo[Zur nächstkleineren Einheit multiplizieren.]
#warning(title: none)[Ohne Titelzeile.]
