// Material, das länger ist als die Seite, bricht um
// erwartet: Zeile 39
// erwartet: ENDE-MARKE
// erwartet: Quelle
#import "@schule/aufgaben:0.3.1": *
#set page(paper: "a6")
#aufgabe[A #material(caption: [Quelle])[
#for i in range(40) [Zeile #i \ ]
ENDE-MARKE
]]
