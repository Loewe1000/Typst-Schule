// trimino: überzählige Ablenker fielen still weg.
// fehler: mm-trimino.trimino: `distractors` hat 9 Einträge, die Form hat aber nur
#import "@preview/mm-trimino:0.5.0": trimino
#trimino(pairs: (([1], [2]), ([3], [4]), ([5], [6])), distractors: range(9).map(i => [#i]))
