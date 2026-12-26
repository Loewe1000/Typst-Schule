// typlace: eine Vorgabe ohne innere Klammer.
// fehler: typlace.sitzordnung: die Vorgabe `apart` erwartet eine Liste von Gruppen aus mindestens zwei Namen
#import "@schule/typlace:0.5.0": *
#sitzordnung("TT", "Anna||Ben\nBen||", constraints: (apart: ("Anna", "Ben"))).points
