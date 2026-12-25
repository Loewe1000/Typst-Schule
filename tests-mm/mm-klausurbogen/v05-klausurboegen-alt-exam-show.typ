// klausurboegen 0.5.0: alter Name in einer Show-Regel – der Name wird vor dem Positionsargument gemeldet
// fehler: mm-klausurbogen.klausurboegen: `exam` heißt jetzt `title`
#import "@preview/mm-klausurbogen:0.5.0": *
#show: klausurboegen.with(exam: "P")
