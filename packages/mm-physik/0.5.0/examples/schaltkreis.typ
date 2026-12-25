#import "@preview/mm-physik:0.5.0": schaltkreis, source, lamp, ammeter
#import "@preview/zap:0.4.0"

#schaltkreis({
  source("q", (0, 0), (0, 3))
  lamp("l", (4, 3), (4, 0))
  ammeter("a", (2, 3), (2, 0))
  zap.wire("q.out", "a.in")
  zap.wire("a.out", "l.in")
  zap.wire("l.out", "q.in")
})
