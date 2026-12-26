// physik 0.5.0: `current: "ac"` ist kein gültiger Wert – erlaubt: `"direct"`, `"alternating"`.
// fehler: mm-physik.source: `current: "ac"` ist kein gültiger Wert – erlaubt: `"direct"`, `"alternating"`
#import "@preview/mm-physik:0.5.0": schaltkreis, source

#schaltkreis({
  source("q", (0, 0), (0, 3), current: "ac")
})
