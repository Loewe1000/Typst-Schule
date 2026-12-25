// `row-height` ist eine Mindesthöhe: langer Inhalt lässt die Zeile wachsen, statt
// überzulaufen; `rows` hängt leere Zeilen an, die nicht zusammenfallen.
// erwartet: MINDESTHOEHE-OK
// erwartet: WAECHST-OK
// erwartet: LEERZEILEN-OK
#import "@preview/mm-arbeitsblatt:0.5.0": *
#context {
  let hoehe(t) = measure(block(width: 10cm, t)).height
  let kurz = hoehe(tabelle(columns: 1, row-height: 2cm, [x]))
  let lang = hoehe(tabelle(columns: 1, row-height: 2cm, lorem(120)))
  let eine = hoehe(tabelle(columns: 2, rows: 1))
  let drei = hoehe(tabelle(columns: 2, rows: 3))
  if kurz >= 2cm and kurz < 2.1cm [MINDESTHOEHE-OK ]
  if lang > kurz [WAECHST-OK ]
  if eine > 0.4cm and drei > 2.5 * eine [LEERZEILEN-OK]
}
