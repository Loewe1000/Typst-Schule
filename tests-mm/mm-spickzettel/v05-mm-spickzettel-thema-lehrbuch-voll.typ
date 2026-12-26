// Thema "lehrbuch", volles Blatt: Akzent, spread, valign, Zellen ohne Überschrift, lose und
// verschachtelte Zellen; nichts läuft über.
// erwartet: Titel lehrbuch
// erwartet: Verschachtelt
// erwartet: Abschnitt
// erwartet: 1 Raster
// erwartet: 1\.1 Eins
// erwartet: 2\.2 Abschnitt
// erwartet: 3 Flach
// erwartet: 4\.1 Kopf
// erwartet: Geheimnis
// erwartet: Zelle ohne Überschrift
// erwartet: Innen drei
// erwartet: Lose ohne Kopf
// erwartet: Box ohne Titel
// erwartet: Text ohne Zelle
// nicht: Inhalt zu lang
#import "bogen/themenbogen.typ": bogen

#bogen("lehrbuch")
