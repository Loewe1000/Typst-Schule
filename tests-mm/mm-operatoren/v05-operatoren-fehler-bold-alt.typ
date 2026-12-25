// operatoren 0.5.0: alter Parametername, auch über `.with`.
// fehler: mm-operatoren.operatoren-liste: `operator-text-bold` heißt jetzt `bold`
#import "@preview/mm-operatoren:0.5.0": operatoren-liste
#let liste = operatoren-liste.with(operator-text-bold: true)
#liste()
