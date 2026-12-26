// Zwei Lösungen derselben Aufgabe kleben nicht aneinander („45“)
// nicht: 45
// erwartet: 4
// erwartet: 5
// nicht: 67
#import "@schule/aufgaben:0.1.1": *
#set_options((loesungen: "folgend"))
#aufgabe[A #loesung[4] #loesung[5]]
#aufgabe[#teilaufgabe[B #loesung[6] #loesung[7]]]
