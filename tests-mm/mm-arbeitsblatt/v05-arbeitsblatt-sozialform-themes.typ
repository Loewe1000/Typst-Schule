// `task-icon-fill` färbt das Symbol im Rand; Themes dürfen den Schlüssel setzen.
// erwartet: Farbe gesetzt
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], theme: (task-icon-fill: red))
#aufgabe(title: [A], method: "pair")[Text]
#context if internal.aufgaben.internal.theme-hook("task-icon-fill") == red [Farbe gesetzt]
