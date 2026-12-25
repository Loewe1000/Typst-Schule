// Die früheren Vorlagen-Optionen sind ein Schlüssel von points-format.
// fehler: aufgaben.set-options: `punkte-template-aufgabe` heißt jetzt `points-format: (task: …)`
#import "@preview/mm-aufgaben:0.5.0": *
#set-options(punkte-template-aufgabe: p => [#p])
