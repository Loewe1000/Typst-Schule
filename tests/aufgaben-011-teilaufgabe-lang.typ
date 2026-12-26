// Eine Teilaufgabe, die länger ist als die Seite, bricht um statt abgeschnitten zu werden
// erwartet: Zeile 39
// erwartet: ENDE-MARKE
#import "@schule/aufgaben:0.1.1": *
#set page(paper: "a6")
#aufgabe[#teilaufgabe[
#for i in range(40) [Zeile #i \ ]
ENDE-MARKE
]]
