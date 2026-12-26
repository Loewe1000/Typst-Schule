// mm-klausurbogen – der Baustein `klausurboegen`. Die Helfer stehen in
// `internal.typ`.

#import "internal/check.typ": check-named, check-positional, fail
#import "internal.typ": (
  allowed-parameters, check-values, font-stack, grade-boundaries, grade-display, package, points-table-content,
  read-columns, sheet, total,
)

/// Erstellt Klausurbögen im A3-Querformat: einmal falten ergibt vier Seiten
/// mit Schreibfeld und Korrekturrand. Seite 1 trägt den Kopf mit Namenszeile
/// und Platz für Punktetabelle, Note und Notenschlüssel.
///
/// Ohne `title` entsteht ein Blankobogen ohne Kopf und Seitenzahlen. Mit
/// `results` (den Zeilen einer CSV-Datei) und `overprint: true` entsteht je
/// Schülerin und Schüler eine Seite, die nur Punktetabelle, Note und
/// Notenschlüssel enthält: Sie wird auf die beschriebenen Bögen gedruckt.
///
/// ```typ
/// #klausurboegen(
///   title: "Mathematik", subtitle: "Analysis",
///   class: "10a", teacher: "MÜ", date: "15.03.2026",
/// )
/// ```
///
/// - title (content, str, none): Titel im Kopf. `none`: Blankobogen ohne Kopf und Seitenzahlen.
/// - subtitle (content, str, none): Untertitel unter dem Titel.
/// - teacher (content, str, none): Kürzel oder Name der Lehrkraft.
/// - class (content, str, none): Klasse oder Kurs.
/// - date (content, str, none): Datum der Arbeit.
/// - logo (content, none): Logo links im Kopf, zum Beispiel `image("logo.svg")` (Inhalt, kein Dateiname als String). `none`: kein Logo.
/// - results (array): Braucht `title`. Zeilen einer CSV-Datei, zum Beispiel `csv("ergebnisse.csv")`: Kopfzeile, Zeile der Maximalpunkte, dann je Schüler eine Zeile. Spalte 1 ist der Name, Spalte 2 die Note, ab Spalte 3 stehen die Aufgaben. Teilaufgaben heißen in der Kopfzeile `"A1 a)"` oder `"A1.1"`; sie stehen in der Tabelle immer bei ihrer Aufgabe. Gleichnamige Spalten (zweimal `"A1 c)"`, weil eine Teilaufgabe aufgeteilt bewertet wurde) werden zu einer Spalte addiert. Eine leere Zelle zählt 0 Punkte, leere Zeilen und Summenspalten werden übersprungen. Summenspalten sind Aufgaben, zu denen es Teilaufgaben gibt, und Aufgaben, deren Maximalpunkte ein Leerzeichen enthalten (`"7.00  7/7"`). Je Schülerzeile entsteht ein Bogen.
/// - overprint (bool): Ergebnisdruck: nur Punktetabelle, Note und Notenschlüssel zum Überdrucken der beschriebenen Bögen. Braucht `results` und `title`.
/// - overprint-name (bool): Setzt beim Ergebnisdruck den Namen aus Spalte 1 klein über „Name:“, zur Kontrolle der Reihenfolge. Wirkt nur mit `overprint`.
/// - stage (str): `"sek-1"` (Noten 1 bis 6) oder `"sek-2"` (15 bis 0 Punkte); bestimmt den Notenschlüssel.
/// - continuation (bool): Folgebogen ohne Ergebnisbereich: kleinerer Kopf, kein „Ergebnis:“, keine Note.
/// - points-table (bool): Platz für die Punktetabelle im Kopf des Folgebogens. Wirkt nur mit `continuation`.
/// - points-table-preprinted (bool): Die Punktetabelle steht schon auf dem Bogen (Arbeit direkt auf dem Bogen mit Vordruck); der Ergebnisdruck setzt dann nur erreichte Punkte, Summe, Note und Notenschlüssel. Wirkt nur mit `overprint`.
/// - proposal (content, str, none): Beschriftung rechts in der Namenszeile des Folgebogens, zum Beispiel `"Vorschlag A"`. Wirkt nur mit `continuation`.
/// - subtask-numbering (str): Typst-Muster für die Teilaufgaben der Punktetabelle. Die Nummer kommt aus der Kopfzeile: `"A1 c)"` und `"A1.3"` stehen mit `"a)"` als „c)", mit `"1.1"` als „3" in der Tabelle (bei zwei Zählzeichen zählt nur der Teil für die Teilaufgabe). Mit `stage: "sek-1"` stehen immer Buchstaben.
/// - pattern (str): Schreibfeld: `"squares"` (kariert) oder `"lines"` (liniert).
/// - grid-size (length): Kantenlänge eines Kästchens bei `pattern: "squares"`.
/// - line-height (length): Zeilenabstand bei `pattern: "lines"`.
/// - correction-margin (length): Breite des Korrekturrands.
/// - correction-margin-side (str): Lage des Korrekturrands: `"outside"` (am Blattrand, geschrieben wird an der Falz) oder `"inside"` (an der Falz).
/// - correction-margin-stroke (stroke): Linie, die den Korrekturrand abgrenzt. Wirkt nur mit `correction-margin-blank: false`.
/// - correction-margin-blank (bool): Der Korrekturrand bleibt weiß. `false`: Das Muster läuft durch, eine Linie grenzt den Rand ab.
/// - offset (dictionary): Verschiebung `(dx:, dy:)` von Tabelle, Note und Notenschlüssel beim Ergebnisdruck, zum Ausgleich des Druckers.
/// - ..unknown (arguments): fängt unbekannte Angaben ab
/// -> content
#let klausurboegen(
  title: none,
  subtitle: none,
  teacher: none,
  class: none,
  date: none,
  logo: none,
  results: (),
  overprint: false,
  overprint-name: false,
  stage: "sek-2",
  continuation: false,
  points-table: true,
  points-table-preprinted: false,
  proposal: none,
  subtask-numbering: "a)",
  pattern: "squares",
  grid-size: 0.5cm,
  line-height: 8mm,
  correction-margin: 5cm,
  correction-margin-side: "outside",
  correction-margin-stroke: 1pt + rgb("FF0613"),
  correction-margin-blank: true,
  offset: (dx: 0cm, dy: 0cm),
  ..unknown,
) = [
  #let settings = (
    title: title,
    subtitle: subtitle,
    teacher: teacher,
    class: class,
    date: date,
    logo: logo,
    results: results,
    overprint: overprint,
    overprint-name: overprint-name,
    stage: stage,
    continuation: continuation,
    points-table: points-table,
    points-table-preprinted: points-table-preprinted,
    proposal: proposal,
    subtask-numbering: subtask-numbering,
    pattern: pattern,
    grid-size: grid-size,
    line-height: line-height,
    correction-margin: correction-margin,
    correction-margin-side: correction-margin-side,
    correction-margin-stroke: correction-margin-stroke,
    correction-margin-blank: correction-margin-blank,
    offset: offset,
  )
  #{
    // 1. Unbekannte Angaben: zuerst die Namen, dann die Positionsargumente. Mit
    // `#show: klausurboegen.with(…)` ist der Dokumentrumpf ein
    // Positionsargument; ein falscher Name soll dann trotzdem gemeldet werden.
    check-named(package, "klausurboegen", unknown.named(), allowed: allowed-parameters)
    check-positional(
      package,
      "klausurboegen",
      unknown,
      hint: "`klausurboegen` nimmt keinen Rumpf – Werte benannt schreiben und als `#klausurboegen(title: …)` aufrufen, nicht mit `#show:`",
    )
    // 2. Typen und Werte der deklarierten Parameter prüfen
    check-values(package, "klausurboegen", settings)
  }

  #set page(paper: "a3", margin: 0cm, flipped: true, header: none, footer: none)
  #set text(12pt, font: font-stack)

  #v(1fr)
  #{
    let function = "klausurboegen"
    // Punktezelle als Zahl; alles andere bekommt eine Meldung statt Typsts „invalid float".
    let points-number(cell, row-name, column-name) = {
      if cell.match(regex("^[+-]?(\\d+\\.?\\d*|\\.\\d+)$")) == none {
        fail(
          package,
          function,
          "`results`: `"
            + repr(cell)
            + "` in der Zeile `"
            + row-name
            + "`, Spalte `"
            + column-name
            + "`, ist keine Zahl – Punkte mit Dezimalpunkt schreiben, zum Beispiel `\"3.5\"`",
        )
      }
      float(cell)
    }

    // Leere Zeilen (zum Beispiel am Ende der Datei) zählen nicht.
    let rows = results.filter(row => row.len() > 1 and row.any(cell => cell.trim() != ""))
    if title == none and overprint {
      fail(
        package,
        function,
        "`overprint: true` ohne `title` – der Ergebnisdruck braucht denselben Kopf wie der leere Bogen, `title` angeben",
      )
    }
    if title == none and rows.len() > 0 {
      fail(
        package,
        function,
        "`results` ohne `title` – der Blankobogen hat keine Namenszeile; `title` angeben oder `results` weglassen",
      )
    }
    if title != none {
      if rows.len() == 0 {
        if overprint {
          fail(package, function, "`overprint: true` ohne `results` – Ergebniszeilen übergeben")
        }
        sheet(settings)
      } else if rows.len() < 3 {
        fail(
          package,
          function,
          "`results` hat nur "
            + str(rows.len())
            + if rows.len() == 1 { " Zeile" } else { " Zeilen" }
            + " – Kopfzeile, Maximalpunkte und je Schüler eine Zeile übergeben",
        )
      } else {
        let header = rows.first()
        let (tasks, sources) = read-columns(header, rows.at(1))
        if sources.len() == 0 {
          fail(package, function, "`results` ohne Aufgaben – ab Spalte 3 je Aufgabe eine Spalte anlegen")
        }

        // Punkte einer Zeile in der Reihenfolge der Punktetabelle.
        let row-points(row, row-name, empty-is-zero) = sources.map(indices => {
          let column-name = header.at(indices.first()).trim()
          if indices.last() >= row.len() {
            fail(
              package,
              function,
              "`results`: die Zeile `"
                + row-name
                + "` ist zu kurz, ihr fehlt eine Zelle zur Spalte `"
                + column-name
                + "` – jede Zeile braucht so viele Zellen wie die Kopfzeile",
            )
          }
          let cells = indices.map(index => row.at(index).trim())
          let filled = cells.filter(cell => cell != "")
          if filled.len() == 0 {
            if empty-is-zero { 0 } else { points-number("", row-name, column-name) }
          } else {
            total(filled.map(cell => points-number(cell, row-name, column-name)))
          }
        })

        let max-points = row-points(rows.at(1), "Maximalpunkte", false)
        for row in rows.slice(2) {
          let name = row.at(0)
          let grade = row.at(1).trim()
          let achieved-points = row-points(row, name, true)

          if not overprint {
            sheet(settings, name: name)
            continue
          }
          if total(max-points) == 0 {
            fail(
              package,
              function,
              "`results`: die Zeile der Maximalpunkte (2. Zeile) ergibt 0 Punkte – ab Spalte 3 die erreichbaren Punkte je Aufgabe eintragen",
            )
          }
          for (indices, reached, possible) in sources.zip(achieved-points, max-points) {
            // Eine Spalte mit 0 möglichen Punkten ist für Zusatzpunkte da.
            if possible != 0 and reached > possible {
              fail(
                package,
                function,
                "`results`: "
                  + str(reached)
                  + " von "
                  + str(possible)
                  + " Punkten in der Zeile `"
                  + name
                  + "`, Spalte `"
                  + header.at(indices.first()).trim()
                  + "` – Punkte prüfen; Zusatzpunkte gehören in eine eigene Spalte mit 0 möglichen Punkten",
              )
            }
          }
          let grades = if stage == "sek-1" { range(1, 7) } else { range(16) }
          if not continuation and (grade.match(regex("^\\d+$")) == none or int(grade) not in grades) {
            fail(
              package,
              function,
              "`results`: Note `"
                + repr(grade)
                + "` in der Zeile `"
                + name
                + "` – in Spalte 2 "
                + if stage == "sek-1" { "die Note als ganze Zahl von 1 bis 6" } else {
                  "die Notenpunkte als ganze Zahl von 0 bis 15"
                }
                + " eintragen",
            )
          }
          sheet(
            settings,
            overprint: true,
            name: name,
            grade-content: grade-display(
              percentage: total(achieved-points) / total(max-points),
              grade: grade,
              stage: stage,
              continuation: continuation,
              offset: offset,
            ),
            points-content: points-table-content(
              columns: tasks,
              max-points: max-points,
              achieved-points: achieved-points,
              overprint: true,
              stage: stage,
              subtask-numbering: subtask-numbering,
              offset: offset,
              part: if points-table-preprinted { "values" } else { "all" },
            ),
            grade-table: grade-boundaries(
              max-points: total(max-points),
              stage: stage,
              overprint: true,
              offset: offset,
            ),
          )
        }
      }
    } else {
      sheet(settings)
    }
  }
]
