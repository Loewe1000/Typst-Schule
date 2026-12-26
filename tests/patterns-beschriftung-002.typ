// patterns 0.0.2: Eine Beschriftung, die breiter ist als die Seite, bricht um
// statt am Seitenrand abgeschnitten zu werden; `content` mit einer Länge
// als `width` (früher „cannot multiply length with length").
// erwartet: ENDE-KARIERT
// erwartet: ENDE-LINIERT
// erwartet: Inhalt im Feld
#import "@schule/patterns:0.0.2": *
#set page(width: 12cm, height: 15cm, margin: 1cm)
#set text(10pt)
#kariert(rows: 8, items: ([kurz], [Langer Text, der über den Seitenrand hinausläuft und deshalb umbrechen muss, sonst fehlt das ENDE-KARIERT]))
#liniert(items: ([kurz], [Langer Text, der über den Seitenrand hinausläuft und deshalb umbrechen muss, sonst fehlt das ENDE-LINIERT]), items-spacing: 2)
#kariert(rows: 6, width: 5cm, content: [Inhalt im Feld])
