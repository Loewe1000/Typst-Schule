// Einstiegsdatei von mm-klassenarbeit 0.5.0. Alles wird namentlich
// gebunden; ein Dokument schreibt `#import "@preview/mm-klassenarbeit:0.5.0": *`.
//
// Der Baustein `klassenarbeit` heißt deutsch, alles in den Klammern ist
// englisch.

// ── Eigenes ──────────────────────────────────────────────────────────────────
#import "klassenarbeit.typ": klassenarbeit
// Keine zugesicherte Schnittstelle; Dokumente benutzen das Modul nicht.
#import "internal.typ"

// ── Die Oberfläche von arbeitsblatt, namentlich weitergereicht ───────────────
// Genau die Exportliste von @preview/mm-arbeitsblatt:0.5.0 ohne dessen `internal`.
// Die Fachbausteine (mm-mathe, mm-physik, mm-informatik, mm-operatoren,
// mm-energie) reicht mm-arbeitsblatt nicht mehr weiter; sie werden bei Bedarf
// selbst importiert.
#import "@preview/mm-arbeitsblatt:0.5.0": (
  // Vorlagen und Helfer
  arbeitsblatt, arbeitsblatt-einzeln, callout-style, conditional-pagebreak, icon-link, lsg, luecke, minipage,
  qr-box, qr-code, subject-accents, subject-names, tabelle, ankreuzfeld, ankreuztabelle, themes, workspace,
  // Kästen
  abstract, conclusion, danger, error, example, experiment, goal, idea, info, memo, notify, question, success, tip,
  warning,
  // die acht Fremdnamen
  canvas, draw, fa-icon, num, plot, qty, stickybox, unit,
  // aufgaben
  aufgabe, erwartung, format-points, get-points, has-solutions, is-print, loesung, material, reset-tasks,
  set-options, show-expectations, show-materials, show-points-table, show-solutions, teilaufgabe, teilaufgaben,
  // mm-raster, mm-luecken
  flex-area, is-flex-area, kariert, liniert, iaword, insert-a-word, reset-iaword,
  // alte Funktionsnamen: brechen mit „heißt jetzt" oder „gibt es nicht mehr" ab
  c_canvas, loesungsmodus, lücke, non-print-pagebreak, print-pagebreak, qrbox, tasks,
  format-punkte, get-punkte-anzeige, get-punkte-position, reset-aufgaben, show-bewertung, show-erwartungen,
  show-loesung, show-loesung-inline, show-loesungen, show-material, show-materialien, show-offene-loesungen,
  flex-feld, ist-flex-feld, iaword-neu,
)
