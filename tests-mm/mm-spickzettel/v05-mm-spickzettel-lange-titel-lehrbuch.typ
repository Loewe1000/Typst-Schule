// mm-spickzettel 0.5.0 (lehrbuch): lange Titel von Blatt, Themenbox und Zelle brechen um, ohne ein Wort
// zu trennen, das in die nächste Zeile passt; das Blatt bleibt einseitig.
// erwartet: Ableitungsregeln
// erwartet: Kurvendiskussion
// erwartet: Zeilen
// erwartet: umbrechen
// erwartet: Seiten 1
#import "@preview/mm-spickzettel:0.5.0": *

#set text(lang: "de")
#show: summify.with(title: [Mathematik – Ableitungsregeln und Kurvendiskussion], paper: "a5", landscape: false, theme: "lehrbuch")
#beside[
  #topic(title: [Ein langer Titel über zwei Zeilen])[#cell(title: [Eine lange Überschrift, die umbrechen muss])[Text]]
][
  #topic(title: [Seite])[#cell[#context [Seiten #counter(page).final().first()]
    // die Kopfzeile ist mit dem Titel gewachsen
    #context assert(page.margin.top > themes.at("lehrbuch").spacing.page.top + 5mm)]]
]
