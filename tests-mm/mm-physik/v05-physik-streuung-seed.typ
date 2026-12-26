// physik 0.5.0: `seed` macht die Abweichungen von `error` wählbar und wiederholbar.
#import "@preview/mm-physik:0.5.0": berechnung, datensatz
#let reihe(seed) = berechnung(x => 5 * x, datasets: (datensatz((1, 2, 3)),), error: 10%, seed: seed).values
#assert.eq(reihe(1), reihe(1))
#assert.ne(reihe(1), reihe(2))
#assert.ne(reihe(-1), reihe(1))
