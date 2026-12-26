// Thema "lehrbuch", leeres Blatt: Titel und Überschriften bleiben, Inhalte verschwinden.
// erwartet: Titel lehrbuch
// erwartet: Verschachtelt
// erwartet: Abschnitt
// erwartet: 1 Raster
// erwartet: 1\.1 Eins
// erwartet: 2\.2 Abschnitt
// erwartet: 3 Flach
// erwartet: 4\.1 Kopf
// nicht: Geheimnis
// nicht: Zelle ohne Überschrift
// nicht: Innen
// nicht: Inhalt
#import "bogen/themenbogen.typ": bogen

#bogen("lehrbuch", visible: false)
