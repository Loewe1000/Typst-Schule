// klausurboegen 0.5.0: Zuordnung der CSV-Spalten. Teilaufgaben stehen bei ihrer
// Aufgabe, auch wenn A2 dazwischen steht; Buchstaben kommen aus dem Kopf (a, c);
// Summenspalten fallen weg, auch hinter den Teilaufgaben; Zellen mit
// Leerzeichen am Rand verschieben nichts; Zusatzpunkte; Summe ohne Rechenrest.
// erwartet: a\) +c\)
// erwartet: mögliche Punkte +6 +5 +4 +1 +16
// erwartet: erreichte Punkte +5,5 +1 +3 +0,5 +10
// erwartet: 1 +3
// erwartet: mögliche Punkte +3 +4 +5 +12
// erwartet: erreichte Punkte +3 +2 +4 +9
// erwartet: erreichte Punkte +1,1 +2,2 +3,3
// erwartet: Aufgabe 1 +Aufgabe 2
// erwartet: mögliche Punkte +4 +6 +0 +10
// erwartet: erreichte Punkte +4 +0 +2 +6
// nicht: b\)
// nicht: 0000
// nicht: Gesamt
#import "@preview/mm-klausurbogen:0.5.0": klausurboegen

#let print = klausurboegen.with(title: "Physik", overprint: true)
#print(results: (("Name", "Note", "A1 a)", "A2", "A1 c)", "Gesamt", "A3"), ("", "", "6", "4", "5", "16.00  16/16", "1"), ("Mia", "9", "5.5", "3", "1", "10.00  10/16", "0.5")))
#print(subtask-numbering: "1.1", results: (("Name", "Note", "A1.1", "A1.3", "A1", "A2"), ("", "", "3", "4", "7.00  7/7", "5"), ("Mia", "9", "3", "2", "5.00  5/7", "4")))
#print(results: (("N", "Note", "A1", "A2"), ("", "", "4.4", "5.5"), ("Mia", "9", "1.1", "2.2")))
#print(subtask-numbering: "1.1", results: (("Name", "Note", "Aufgabe 1 a)", "Aufgabe 1 b)", "Aufgabe 2 a)", "Aufgabe 2 b)"), ("", "", "3", "4", "5", "6"), ("Mia", "9", "3", "2", "4", "1")))
#print(results: (("Name", "Note", "A1", "A2", "Zusatz"), ("", "", "4", "6", "0"), ("Mia", "9", " 4 ", " ", "2")))
