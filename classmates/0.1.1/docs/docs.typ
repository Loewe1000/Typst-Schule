// Handbuch (PDF) und Website (HTML) in einem Lauf:
//
//   typst compile docs.typ build --format bundle --features bundle,html --root /
//
// Der Inhalt steht in `content.typ` und ist für beide Ausgaben derselbe.

#import "@schule/schuldocs:0.3.1": *

#let pkg = toml("../typst.toml")

#show: docs.with(
  toml: pkg,
  lang: "en",
  split: true,
  toc-depth: 3,
  authors: pkg.package.at("authors", default: ()),
  abstract: [
    *classmates* draws friendly comic-style portraits of people for worksheets,
    slides and handouts: children, adults and seniors, ten facial
    expressions, twelve hairstyles, six skin tones, six tops and fourteen
    extras such as glasses, beards, headscarves and headphones, in four
    styles. Everything is drawn with CeTZ, so there are no image rights to
    clear.
  ],
  links: (
    (name: "GitHub", url: "https://github.com/lkoehl/classmates"),
  ),
)

#include "content.typ"
