#import "@schule/arbeitsblatt:0.2.4": *

// Titel ohne Aufzählung: `[2. Klassenarbeit]` ist für Typst eine Aufzählung mit
// einem Eintrag; im Titel ist die Zahl Text. Alles andere bleibt unverändert.
#let _titel-inline(titel) = {
  if type(titel) != content { return titel }
  let teile = if titel.has("children") { titel.children } else { (titel,) }
  let mit-zahl(teil) = teil.func() == enum.item and type(teil.at("number", default: auto)) == int
  if teile.filter(teil => teil.func() == enum.item).len() != 1 or not teile.any(mit-zahl) { return titel }
  teile.map(teil => if mit-zahl(teil) { [#str(teil.number). #teil.body] } else { teil }).join()
}

/// Creates a new klassenarbeit (class test/exam)
///
/// - title (string): Title of the exam.
/// - subtitle (string): Subtitle of the exam.
/// - class (string): Class designation.
/// - date (string): Date of the exam.
/// - logo (content): Logo to display in header.
/// - teacher (string): Teacher name.
/// - student (string): Student name.
/// - table (array): Additional info table rows.
/// - stufe (string, boolean): "I" for Sekundarstufe I, "II" for Sekundarstufe II.
/// - info-table (boolean): Whether to show info table with name.
/// - name-repeat (boolean): Whether to repeat the student name field in the page header on every page.
/// - erwartungen (boolean): Whether to show expectations/rubric.
/// - page-numbering (boolean, string): Page numbering mode:
///   - `true` or `"reset"`: Show page numbers, reset counter for each klassenarbeit (default).
///   - `"continuous"`: Show page numbers, continue numbering across multiple klassenarbeiten.
///   - `false`: No page numbers.
/// - klausurboegen (boolean): Whether to generate exam sheets.
/// - ergebnisse (array): Student results for exam sheets.
/// - page-settings (dictionary): Additional page settings.
/// - klausurboegen (dictionary): Settings for exam sheet generation.
/// - punkte-template (function, dictionary): Template for BE (points) display. Can be a function for both aufgabe and teilaufgabe, or a dictionary with keys "aufgabe" and "teilaufgabe" for individual templates. Example: `punkte => [*#punkte BE*]` or `(aufgabe: punkte => [*#punkte BE*], teilaufgabe: punkte => [_(#punkte BE)_])`.
/// - ..args (any): Additional arguments passed to arbeitsblatt (e.g. font, math-font, font-size, figure-font-size, teilaufgabe-numbering, punkte, loesungen, materialien, etc.).
#let _ = counter("klassenarbeit")
#let klassenarbeit(
  subtitle: "",
  date: "",
  logo: "angela",
  teacher: "",
  student: "",
  name-field: "Name",
  name-repeat: false,
  info-table: false,
  page-numbering: true,
  klausurboegen: false,
  erwartungen: true,
  punkte-template: none,
  ..args,
  body,
) = context {
  let subtitle = _titel-inline(subtitle)
  let date = _titel-inline(date)
  let teacher = _titel-inline(teacher)
  // Counter ZUERST erhöhen, damit die ID korrekt ist
  counter("klassenarbeit").step()

  // Page-Counter nur zurücksetzen wenn page-numbering == true oder "reset"
  if page-numbering == true or page-numbering == "reset" {
    counter(page).update(1)
  }

  // Hole die aktuelle Klassenarbeit-ID direkt als Zahl
  let current-ka-id = counter("klassenarbeit").get().first()
  let ka-label = label("ende-arbeitsblatt-id-" + str(current-ka-id))

  let table = if type(info-table) != bool and type(info-table) == array {
    info-table
  } else { () }
  let page-settings = args.named().at("page-settings", default: (:))
  let title = _titel-inline(args.named().at("title", default: ""))
  let class = _titel-inline(args.named().at("class", default: ""))
  // Extract font from args for internal use
  let font = args.named().at("font", default: "Myriad Pro")
  let math-font = args.named().at("math-font", default: "Fira Math")
  font = (font, "Fira Sans", "New Computer Modern Sans", "DejaVu Sans")
  math-font = (math-font, "New Computer Modern Sans Math")

  let name-field-block = {
    if name-field != none {
      text(14pt, weight: "semibold")[#name-field: #h(0.25em) #student]
    }
  }

  set page(
    footer: if page-numbering != false {
      context [
        #let current-page = counter(page).at(here()).at(0)
        #let end-page = counter(page).at(ka-label).at(0)
        // Bei "continuous": Hole die letzte Seite der LETZTEN Klassenarbeit im Dokument
        #let last-page = if page-numbering == "continuous" {
          let total-ka = counter("klassenarbeit").final().first()
          let last-ka-label = label("ende-arbeitsblatt-id-" + str(total-ka))
          counter(page).at(last-ka-label).at(0)
        } else {
          end-page
        }
        #if current-page <= end-page [
          #set text(8pt, font: font)
          #set align(right)
          Seite #current-page von #last-page
        ]
      ]
    },
  )

  let header(title: "", subtitle: "", class: "", date: "", teacher: "", logo: none) = {
    import "logos.typ": logos
    if logo in logos.keys() {
      logo = image(bytes(logos.at(logo)))
    }
    set text(font: font, hyphenate: true, lang: "de")
    std.table(
      columns: (2.5cm, 1fr, 2.5cm),
      align: center + horizon,
      stroke: none,
      inset: 3pt,
      ..if logo != none {
        (
          std.table.cell(rowspan: 2, align: left + horizon, inset: (rest: 0pt, bottom: 4pt))[#text(16pt, weight: "semibold")[#box(height: 1cm)[#logo]]],
          std.table.cell(rowspan: 2)[#stack(
            spacing: 0mm,
            text(16pt, weight: "semibold")[#title],

            if subtitle != "" {
              v(2mm)
              text(12pt, weight: "regular")[#subtitle]
            },
          )],
          std.table.cell(align: right + horizon)[#text(11pt, weight: "regular")[#date]],
          std.table.cell(align: right + horizon)[#text(11pt, weight: "regular")[#if class != "" and teacher != "" [#class - #teacher] else [#class#teacher]]],
        )
      } else {
        (
          [],
          std.table.cell(rowspan: 2)[#text(16pt, weight: "semibold")[#title]],
          std.table.cell(align: right + horizon)[#date],
          [],
          std.table.cell(align: right + horizon)[#if class != "" and teacher != "" [#class - #teacher] else [#class#teacher]],
        )
      },
      std.table.hline(stroke: 0.5pt + luma(200)),
      ..if name-repeat {
        (
          std.table.cell(align: left + horizon, inset: (x: 0pt, y: 14pt))[#name-field-block],
          std.table.hline(stroke: 0.5pt + luma(200)),
        )
      },
    )
    context if name-repeat and here().page() != 1 {
      v(14pt)
    }
  }

  // Standard-Margin für Klassenarbeiten definieren
  let klassenarbeit-margin = (top: 1cm, bottom: 1cm, left: 1.5cm, right: 1.5cm)

  // Alle page-settings zusammenstellen
  let final-page-settings = page-settings
  if "margin" not in page-settings.keys() {
    final-page-settings.insert("margin", klassenarbeit-margin)
  }

  // Handle punkte-template parameter
  if punkte-template != none {
    if type(punkte-template) == function {
      // Beide Templates gleich setzen
      set-options((
        punkte-template-aufgabe: punkte-template,
        punkte-template-teilaufgabe: punkte-template,
      ))
    } else if type(punkte-template) == dictionary {
      // Individuell setzen
      let opts-update = (:)
      if "aufgabe" in punkte-template.keys() {
        opts-update.insert("punkte-template-aufgabe", punkte-template.aufgabe)
      }
      if "teilaufgabe" in punkte-template.keys() {
        opts-update.insert("punkte-template-teilaufgabe", punkte-template.teilaufgabe)
      }
      if opts-update.keys().len() > 0 {
        set-options(opts-update)
      }
    }
  }

  show: arbeitsblatt.with(
    title: title,
    print: true,
    header-ascent: 0%,
    custom-header: header(
      title: title,
      subtitle: subtitle,
      date: date,
      class: class,
      teacher: teacher,
      logo: logo,
    ),
    page-settings: final-page-settings,
    ..args,
  )

  if info-table != false and table != () {
    let table-cells = if type(table) == array and type(table.at(0)) == array {
      table
    } else {
      table.chunks(2)
    }.map(row => {
      (
        std.table.cell(
          inset: (left: 0pt, top: 6pt, bottom: 6pt, right: 6pt),
          [*#row.at(0):*],
        ),
        [#{
          row.at(1)
        }],
      )
    })

    if not name-repeat {
      if name-field != none {
        v(14pt)
        text(14pt, weight: "semibold")[#name-field: #h(0.25em) #student]
        v(14pt, weak: true)
      }
    }

    std.table(
      columns: (auto, 1fr),
      align: left,
      inset: 6pt,
      stroke: none,
      std.table.hline(stroke: 0.5pt + luma(200)),
      ..if table-cells.len() > 0 {
        table-cells.flatten()
      },
      std.table.hline(stroke: 0.5pt + luma(200)),
    )
  } else if not name-repeat {
    if name-field != none {
      v(14pt)
      name-field-block
      v(-3pt)
      line(length: 100%, stroke: 0.5pt + luma(200))
      v(6pt)
    }
  }

  body

  // Setze das Label mit der fixierten Klassenarbeit-ID
  [#metadata("ende-des-dokuments") #ka-label]


  if erwartungen == true {
    show-erwartungen(new-page: true)
  }

  [
    #if klausurboegen != false and ((type(klausurboegen) == dictionary and klausurboegen.at("show", default: true) == true) or klausurboegen == true) {
      import "@schule/klausurboegen:0.0.3": *

      klausurbögen(
        exam: title,
        subexam: subtitle,
        teacher: teacher,
        class: class,
        date: date,
        result: if type(klausurboegen) == dictionary and "ergebnisse" in klausurboegen.keys() and klausurboegen.at("ergebnisse") != none {
          true
        } else {
          false
        },
        ..if type(klausurboegen) == dictionary and "ergebnisse" in klausurboegen.keys() and klausurboegen.at("ergebnisse") != none {
          (students: klausurboegen.at("ergebnisse"))
        },
        ..if type(klausurboegen) == dictionary {
          let parameter = klausurboegen
          if parameter.keys().contains("ergebnisse") {
            let _ = parameter.remove("ergebnisse")
          }
          parameter
        },
      )
    }
  ]
}
