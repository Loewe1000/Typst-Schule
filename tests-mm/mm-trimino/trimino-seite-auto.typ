// trimino und domino: auf Seiten mit `height: auto` brach der Aufruf mit
// „cannot compare auto and length" ab.
// erwartet: Trimino
// erwartet: Domino
#import "@preview/mm-trimino:0.5.0": domino, trimino
#set page(paper: "a4", margin: 1.5cm, height: auto)
#trimino(pairs: range(9).map(i => ([#i], [#(i + 10)])))
#domino(pairs: range(9).map(i => ([#i], [#(i + 10)])))
#domino(layout: "stack", word: none, pairs: range(9).map(i => ([#i], [#(i + 10)])))
