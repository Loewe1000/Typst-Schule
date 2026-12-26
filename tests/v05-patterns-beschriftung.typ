// patterns 0.5.0: Eine Beschriftung, die breiter ist als die Seite, bricht um
// statt am Seitenrand abgeschnitten zu werden.
// erwartet: ENDE-KARIERT
// erwartet: ENDE-LINIERT
#import "@schule/patterns:0.5.0": *
#set page(width: 12cm, height: 15cm, margin: 1cm)
#set text(10pt)
#kariert(8, items: ([kurz], [Langer Text, der über den Seitenrand hinausläuft und deshalb umbrechen muss, sonst fehlt das ENDE-KARIERT]))
#liniert(items: ([kurz], [Langer Text, der über den Seitenrand hinausläuft und deshalb umbrechen muss, sonst fehlt das ENDE-LINIERT]), item-rows: 2)
