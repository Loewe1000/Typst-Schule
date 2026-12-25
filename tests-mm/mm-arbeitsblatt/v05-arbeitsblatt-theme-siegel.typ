// Theme "siegel": Kopf mit Fachzeile und Titel in Caesar, Aufgabenkopf, Teilaufgabe, Lösung, Kasten, Material.
// erwartet: I ?N ?F ?O ?R ?M ?A ?T ?I ?K
// erwartet: Geheime Briefe
// erwartet: J ?H ?K ?H ?L ?P ?H +E ?U ?L ?H ?I ?H
// erwartet: Caesar knacken
// erwartet: a\) +Entschlüsseln
// erwartet: Lösung a\)
// erwartet: M ?E ?R ?K ?E
// erwartet: Material zu Aufgabe 1
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [Geheime Briefe], class: "IF-11", theme: "siegel", print: true, solutions: "in-place", points: "all", copyright-url: "https://example.org")
#aufgabe(title: [Caesar knacken], method: "pair")[
  + Entschlüsseln Sie PDULD. #loesung[MARIA] #erwartung(2)[richtig]
  #material(caption: [Tabelle])[Daten]
]
#aufgabe[Ohne Titel, mit hängender Marke.]
#memo[Klartext wird zu Geheimtext.]
#warning(title: none)[Ohne Titelzeile.]
