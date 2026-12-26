// Material in einer Teilaufgabe mit Theme: kein Seitenumbruch im Block (brach früher ab).
// erwartet: MATERIAL
#import "@preview/mm-aufgaben:0.5.0": *
#internal.theme-state.update((subtask: it => strong(it)))
#show enum.item: it => context if not internal.in-solution-state.get() { teilaufgabe(it.body) } else { it }
#aufgabe(title: [G])[
  + eins
  + zwei #material(caption: [Bild])[MATERIAL]
]
