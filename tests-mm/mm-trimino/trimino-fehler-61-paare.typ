// trimino: 61 Paare endeten in der rohen Meldung „array is empty".
// fehler: mm-trimino.trimino: für 61 Paare gibt es keine passende Form – möglich sind 60 oder 62 Paare
#import "@preview/mm-trimino:0.5.0": trimino
#trimino(pairs: range(61).map(i => ([#i], [#(i + 100)])))
