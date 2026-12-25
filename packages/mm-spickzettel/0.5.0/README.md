# mm-spickzettel

*Lay out cheat sheets as grids of colored topic boxes.*

Mit `mm-spickzettel` setzen Sie Zusammenfassungen und Spickzettel als übersichtliches Raster aus farbigen Themenboxen: Formeln, Merksätze und Regeln einer Unterrichtseinheit passen so auf ein Blatt. Aus demselben Quelltext entsteht auf Wunsch eine Lernversion mit leeren Feldern, die die Klasse selbst ausfüllt. Gedacht ist das Paket für Lehrkräfte, die Material in Typst setzen und Lernzettel für ihre Klassen vorbereiten.

![Zusammenfassung "Physik – Mechanik" mit zwei blauen Themenboxen nebeneinander: Kinematik mit den Formeln für gleichförmige und beschleunigte Bewegung, Dynamik mit Kraft und Impuls](assets/bild-1.png)

## Schnellstart

Der Quelltext des Bildes oben. `summify` richtet das Blatt ein, `beside` stellt Themenboxen nebeneinander, `topic` ist eine Box mit Titel, `cell` eine Zelle darin. Mehrere Zellen untereinander ordnet `cell-rows` an, nebeneinander `cell-columns`; beide ziehen Trennlinien dazwischen.

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Physik – Mechanik], paper: "a6", theme: "modern-blue")

#beside[
  #topic(title: [Kinematik])[
    #cell-rows[
      #cell(title: [Gleichförmige Bewegung])[$s = v dot t$]
    ][
      #cell(title: [Beschleunigte Bewegung])[$v = a dot t$]
    ]
  ]
][
  #topic(title: [Dynamik])[
    #cell-rows[
      #cell(title: [Kraft])[$F = m dot a$]
    ][
      #cell(title: [Impuls])[$p = m dot v$]
    ]
  ]
]
```

Ohne Angabe ist das Blatt A3 quer. Mit `paper` und `landscape` wählen Sie ein anderes Format, hier A6 quer, damit das Beispiel kompakt bleibt.

## Lernmodus: Blatt zum Ausfüllen

Mit `visible: false` bleiben die Titel stehen, die Inhalte der Zellen verschwinden, der Platz dafür bleibt frei. So haben Sie die Lösung und das Arbeitsblatt aus einer Quelle.

![Dieselbe Zusammenfassung "Physik – Mechanik" mit leeren Zellen: Überschriften und Rahmen sind da, die Formeln fehlen](assets/bild-2.png)

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Physik – Mechanik], paper: "a6", theme: "modern-blue", visible: false)

#beside[
  #topic(title: [Kinematik])[
    #cell-rows[
      #cell(title: [Gleichförmige Bewegung])[$s = v dot t$]
    ][
      #cell(title: [Beschleunigte Bewegung])[$v = a dot t$]
    ]
  ]
][
  #topic(title: [Dynamik])[
    #cell-rows[
      #cell(title: [Kraft])[$F = m dot a$]
    ][
      #cell(title: [Impuls])[$p = m dot v$]
    ]
  ]
]
```

Einzelne Zellen können mit `cell(visible: true)` oder `cell(visible: false)` vom Gesamtwert abweichen.

## Ein größeres Blatt

Boxen lassen sich mit `beside` und `below` zu einem ganzen Blatt verschachteln. `ratios` legt fest, wie viel Platz jede Box bekommt. Mit `section` setzen Sie eine Abschnittsüberschrift in eine Box, `cell-rows` trennt mehrere Zellen durch Linien.

![Mechanik-Zusammenfassung in orange: oben Kinematik und Newton, unten Arbeit und Energie, jeweils mit Formeln in Zellen](assets/bild-3.png)

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Physik – Mechanik], paper: "a4", theme: "warm-sunset")

#below(ratios: (3fr, 2fr))[
  #beside(ratios: (2fr, 1fr))[
    #topic(title: [Kinematik])[
      #section[Gleichmäßig beschleunigte Bewegung]
      #cell-columns[
        #cell(title: [Weg], align: center)[$s = 1/2 a t^2$]
      ][
        #cell(title: [Geschwindigkeit], align: center)[$v = a dot t$]
      ]
    ]
  ][
    #topic(title: [Newton])[
      #cell-rows[
        #cell[Ohne Kraft keine Beschleunigung]
      ][
        #cell[$F = m dot a$]
      ][
        #cell[Actio = Reactio]
      ]
    ]
  ]
][
  #beside[
    #topic(title: [Arbeit])[
      #cell(title: [Definition])[$W = F dot s$]
    ]
  ][
    #topic(title: [Energie])[
      #cell-rows[
        #cell(title: [kinetisch])[$E_"kin" = 1/2 m v^2$]
      ][
        #cell(title: [Lage])[$E_"pot" = m g h$]
      ]
    ]
  ]
]
```

Eine Box mit mehreren Zellen braucht `cell-rows` oder `cell-columns`; mehrere lose `cell` untereinander passen nicht alle in die Box.

## Farben anpassen

Es gibt vier Farbthemen: `"default"`, `"modern-blue"`, `"warm-sunset"` und `"dark-pro"`. Einzelne Werte ändern Sie mit `theme-overrides`, ohne ein ganzes Thema zu bauen.

![Zusammenfassung "Chemie – Atombau" in Grün: eine Box mit drei Spalten für Proton, Neutron und Elektron](assets/bild-4.png)

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(
  title: [Chemie – Atombau],
  paper: "a6",
  theme-overrides: (
    colors: (primary: rgb("#15803d"), surface: rgb("#dcfce7"), border: rgb("#166534")),
    sizes: (radius: 2pt),
  ),
)

#topic(title: [Bausteine des Atoms])[
  #cell-columns[
    #cell(title: [Proton], align: center)[positiv, im Kern]
  ][
    #cell(title: [Neutron], align: center)[ungeladen, im Kern]
  ][
    #cell(title: [Elektron], align: center)[negativ, in der Hülle]
  ]
]
```

## Funktionen im Überblick

| Funktion | Wofür |
| --- | --- |
| `summify` | Richtet das Blatt ein (Titel, Papier, Thema, Lernmodus); mit `#show: summify.with(…)` |
| `topic(title: …)` | Themenbox mit farbigem Titelreiter |
| `section` | Abschnittsüberschrift innerhalb einer Box |
| `cell(title: …, align: …)` | Zelle mit Inhalt, optional mit eigener Überschrift |
| `beside`, `below` | Boxen nebeneinander oder untereinander; `ratios` verteilt den Platz |
| `cell-columns`, `cell-rows` | Zellen in einer Box nebeneinander oder untereinander, jeweils mit Trennlinien |
| `cell-grid` | Allgemeine Anordnung, mit `direction`, `dividers`, `gutter` und `ratios` |
| `set-theme`, `set-theme-overrides` | Thema mitten im Dokument wählen oder einzelne Werte ändern |
| `themes` | Die vordefinierten Themen als Dictionary |

Die wichtigsten Optionen von `summify`:

| Option | Bedeutung | Vorgabe |
| --- | --- | --- |
| `title` | Titel in der Kopfzeile | keiner |
| `paper` | Papierformat, etwa `"a4"` | `"a3"` |
| `landscape` | Querformat | `true` |
| `visible` | Inhalte der Zellen zeigen (`false` = Lernmodus) | `true` |
| `theme` | Name eines Themas | `"default"` |
| `theme-overrides` | Einzelwerte für `colors`, `spacing`, `sizes`, `typography` | keine |

## Schriften

Das Paket bringt keine Schriften mit. Die Themen verwenden New Computer Modern, das bereits zu Typst gehört. Möchten Sie eine andere Schrift, setzen Sie sie über `theme-overrides: (typography: (font: "Ihre Schrift"))`. Fehlt sie auf Ihrem Rechner, meldet Typst "unknown font family" und nimmt stattdessen eine andere; das ist harmlos.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
