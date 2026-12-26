// mm-spickzettel 0.5.0: `math-air` macht Zeilen mit Brüchen und Wurzeln höher, Zeilen ohne nicht;
// eine lange Formel bricht trotzdem um.
// erwartet: hoch ja, flach gleich, Seiten 1
#import "@preview/mm-spickzettel:0.5.0": *

#let marke(name) = [#box(width: 0pt, height: 1pt)#label(name)]
#let ort(name) = locate(label(name)).position()
#let absatz(name, formel) = [Text#marke(name + "a") \ mit #formel darin \ Ende#marke(name + "b")]

#show: summify.with(title: none, paper: "a5", theme: "lehrbuch")
#topic[
  #cell-rows(ratios: (auto, auto, auto, auto))[
    #cell[#absatz("hoch", $sqrt(a / b)$)]
  ][
    #cell[#absatz("flach", $a + b$)]
  ][
    #cell[#absatz("ohne", [nichts])]
  ][
    #cell[Lang: $a + b + c + d + e + f + g + h + i + j + k + l + m + n + o + p + q + r + s + t + u + v + w + x + y + z + a + b + c + d + e + f + g + h = sqrt(2)$. #context {
      let spanne(n) = ort(n + "b").y - ort(n + "a").y
      [hoch #if spanne("hoch") > spanne("ohne") + 7.5pt [ja] else [nein], flach #if calc.abs(spanne("flach") - spanne("ohne")) < 0.6pt [gleich] else [verschieden], Seiten #counter(page).final().first()]
    }]
  ]
]
