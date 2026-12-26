#import "@preview/mm-physik:0.5.0": schaltkreis, source, lamp, ammeter
#import "@preview/zap:0.4.0"

#schaltkreis({
  source("q", (0, 0), (0, 3))
  ammeter("a", (0, 3), (4, 3))
  lamp("l", (4, 3), (4, 0))
  zap.wire("l.out", (0, 0))
})
