# mm-aufgaben

Set tasks with subtasks, solutions, materials and points.

Aufgaben und Teilaufgaben für den Unterricht: Lösungen (direkt, nach der Aufgabe oder gesammelt am Ende), Materialien, Erwartungshorizont mit Punkten und Punktetabelle. Das Paket ist das Fundament der Familie `mm-arbeitsblatt` und `mm-klassenarbeit`, die seine Funktionen weiterreichen. Es lässt sich aber auch allein verwenden.

## Import

```typ
#import "@preview/mm-aufgaben:0.5.0": *
```

## Beispiel: Aufgabe mit Teilaufgaben, Lösung und Punkten

```typ
#import "@preview/mm-aufgaben:0.5.0": *

#set-options(solutions: "in-place", points: "all")

#aufgabe(title: [Bruchrechnung], method: "pair")[
  Berechne $3/4 + 1/2$.

  #teilaufgabe[Bestimme den Hauptnenner. #loesung[4] #erwartung(1)[Hauptnenner 4]]
  #teilaufgabe[Addiere die Brüche. #loesung[$5/4$] #erwartung(2)[Ergebnis $5/4$]]
]

#show-points-table()
#show-expectations()
```

## Beispiel: Lösungen gesammelt am Ende

```typ
#import "@preview/mm-aufgaben:0.5.0": *

#set-options(solutions: "at-end", points: "tasks")

#aufgabe(title: [Prozentrechnung])[
  Ein Fahrrad kostet 240 €. Es wird um 15 % reduziert. Wie viel kostet es jetzt?
  #loesung[$240 dot 0,85 = 204$ €]
  #erwartung(3)[Rechnung und Ergebnis]
]

#aufgabe(title: [Gleichungen])[
  Löse die Gleichungen.
  #teilaufgaben(
    items: ([$2x + 3 = 11$], [$5x - 4 = 3x + 6$]),
    item-solutions: ([$x = 4$], [$x = 5$]),
  )
]

#pagebreak()
#show-solutions()
```

## Funktionen

Die Bausteine heißen deutsch (`aufgabe`, `teilaufgabe`, `teilaufgaben`, `loesung`, `erwartung`, `material`), alles in den Klammern ist englisch. Optionen setzt `set-options(…)`. Ausgabe und Abfragen: `show-solutions`, `show-materials`, `show-expectations`, `show-points-table`, `get-points`, `format-points`, `has-solutions`, `is-print`, `reset-tasks`.

Alte Namen und Werte brechen mit einer Meldung ab, die den neuen Namen nennt, zum Beispiel ``mm-aufgaben.set-options: `loesungen` heißt jetzt `solutions` ``.

## Schriften

Das Paket legt keine Schrift fest und liefert keine mit; es verwendet die Schrift des Dokuments.

## Lizenz

MIT, siehe `LICENSE`.
