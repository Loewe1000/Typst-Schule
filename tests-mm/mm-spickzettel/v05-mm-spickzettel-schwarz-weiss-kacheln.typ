// Schwarz-Weiß-Modus im Thema "kacheln": Thema, Akzente und alles Farbige im Inhalt werden grau.
// grau: ja
// erwartet: Titel kacheln
// erwartet: Stützvektor
// nicht: Inhalt zu lang
#import "bogen/themenbogen.typ": bogen
#import "bogen/bunt.typ": bunt

#bogen("kacheln", monochrome: true)
#bunt("kacheln", monochrome: true)
