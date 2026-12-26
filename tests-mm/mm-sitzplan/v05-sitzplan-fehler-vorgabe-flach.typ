// mm-sitzplan: eine Vorgabe ohne innere Klammer.
// fehler: mm-sitzplan.sitzordnung: die Vorgabe `apart` erwartet eine Liste von Gruppen aus mindestens zwei Namen
#import "@preview/mm-sitzplan:0.5.0": *
#sitzordnung("TT", "Anna||Ben\nBen||", constraints: (apart: ("Anna", "Ben"))).points
