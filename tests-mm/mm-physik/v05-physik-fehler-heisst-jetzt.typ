// physik 0.5.0: ein alter Parametername bricht mit „heißt jetzt" ab.
// fehler: mm-physik.messwerttabelle: `amount` heißt jetzt `count`
#import "@preview/mm-physik:0.5.0": datensatz, messwerttabelle

#messwerttabelle(datensatz((1, 2, 3), name: "Zeit", unit: "s"), amount: 2)
