// Alter Parametername, auch über `.with`.
// fehler: mm-spickzettel.summify: `flipped` heißt jetzt `landscape`
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(flipped: false)
Text
