// fehler: braucht Augen
#import "@preview/mm-trimino:0.5.0": trimino
#trimino(pairs: range(9).map(i => ([#i], [#i])), corners: "wheel", theme: (wheel: none, pips: false))
