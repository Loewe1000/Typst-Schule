// Mehrere Lösungen einer Aufgabe stehen getrennt; eigene Nummern gehen nicht verloren.
// erwartet: ii\) ?35
// nicht: 535
// nicht: 45
#import "@preview/mm-aufgaben:0.5.0": *
#set-options(solutions: "after-task")
#aufgabe[#teilaufgaben(numbering: "i)", items: ([$2 + 3$], [$5 dot 7$]), item-solutions: ([$5$], [$35$]))]
#aufgabe[B #loesung[4] #loesung[5]]
#show-solutions(inline: true)
