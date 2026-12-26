// Titel mit Zahl davor sind Text, keine Teilaufgabe.
// erwartet: 2\. Blatt
// erwartet: 5\. Klasse
// erwartet: 3\. Teil
#import "@schule/arbeitsblatt:0.2.3": *
#show: arbeitsblatt.with(title: [2. Blatt], class: [5. Klasse])
#aufgabe(title: [3. Teil])[
  + eins
  + zwei
]
