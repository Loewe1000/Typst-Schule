// Die neuen Schlüssel lassen sich mit `theme-overrides` und `set-theme-overrides` setzen.
// erwartet: 1 Nummeriert
// erwartet: 1\.1 Erste
// erwartet: 1\.2 Zweite
// erwartet: Danach
// nicht: 2\.1
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(
  title: [Neue Schlüssel],
  paper: "a5",
  theme-overrides: (
    colors: (palette: (red, blue), grid: luma(230), shadow: luma(200)),
    sizes: (headline: 1.6em, divider: 0.5pt),
    typography: (title-font: "Libertinus Serif", header-font: ("Libertinus Serif",), tracking-limit: 0.01em),
    style: (title: "double", tab: "band", header: "chip", dividers: "inset", box: "closed", numbering: "decimal", paper: "grid"),
  ),
)

#beside[
  #topic(title: [Nummeriert])[#cell(title: [Erste])[x] #cell(title: [Zweite])[y]]
][
  #set-theme-overrides(
    colors: (palette: ()),
    sizes: (divider: auto),
    typography: (title-font: auto, header-font: auto),
    style: (numbering: "none", paper: "plain", title: "headline", tab: "tape", header: "highlighter", dividers: "hand", box: "note"),
  )
  #topic(title: [Danach])[#cell(title: [Ohne Nummer])[x]]
]
