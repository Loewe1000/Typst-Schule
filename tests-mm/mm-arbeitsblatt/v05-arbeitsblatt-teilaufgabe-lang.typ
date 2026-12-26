// Eine Teilaufgabe, die länger ist als die Seite, bricht um; nichts fällt weg.
// erwartet: Seiten: 2
// erwartet: ZEILE-70
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], print: true, page-settings: (footer: none))
#aufgabe(title: [Lang])[
  + #for i in range(1, 71) [ZEILE-#i \ ]
]
Seiten: #context here().page()
