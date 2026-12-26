// Zwei Lösungen derselben Aufgabe kleben nicht aneinander („45“)
// nicht: 45
// erwartet: 4
// erwartet: 5
// nicht: 67
#import "@schule/aufgaben:0.5.0": *
#set-options(solutions: "after-task")
#aufgabe[A #loesung[4] #loesung[5]]
#aufgabe[#teilaufgabe[B #loesung[6] #loesung[7]]]
