// Schwarz-Weiß-Modus im Thema "classic": Thema, Akzente und alles Farbige im Inhalt werden grau.
// grau: ja
// erwartet: Titel classic
// erwartet: Stützvektor
// nicht: Inhalt zu lang
#import "bogen/themenbogen.typ": bogen
#import "bogen/bunt.typ": bunt

#bogen("classic", monochrome: true)
#bunt("classic", monochrome: true)
