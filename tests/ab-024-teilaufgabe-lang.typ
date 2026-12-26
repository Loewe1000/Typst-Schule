// Eine Teilaufgabe, die länger ist als die Seite, bricht um.
// erwartet: ZEILE-70
// erwartet: Seiten: 2
#import "@schule/arbeitsblatt:0.2.4": *
#show: arbeitsblatt.with(title: [T], print: true)
#aufgabe(title: [L])[
  + #for i in range(1, 71) [ZEILE-#i \ ]
]
Seiten: #context here().page()
