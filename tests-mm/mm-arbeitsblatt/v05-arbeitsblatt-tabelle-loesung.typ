// tabelle in der Lösung: `lsg` in den Zellen ist sichtbar, eine Zeile darf als Liste stehen.
// erwartet: GEHEIM
// erwartet: ZEILE-ALS-LISTE
// erwartet: Kopfspalte
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], solutions: "in-place", print: true)
#tabelle(columns: (auto, 1fr), header-column: true, striped: true, [Kopfspalte], lsg[GEHEIM], ([ZEILE-ALS-LISTE], [x]))
