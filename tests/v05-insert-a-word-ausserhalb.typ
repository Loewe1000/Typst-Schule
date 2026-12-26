// Ein Wort gehört nur zu dem Block, in dem es steht: Wörter vor und nach einem
// Block kommen in keine Wortbank, Wörter nach einem inneren Block in die äußere.
// nicht: Igel
// nicht: Maus
// erwartet: (eins drei|drei eins)
// nicht: (zwei drei|drei zwei)
#import "@schule/insert-a-word:0.5.0": insert-a-word, iaword
#set page(width: 14cm, height: auto)

Vorher #iaword[Igel].

#insert-a-word(uniform-blanks: true)[Der #iaword[Hund] bellt, das #iaword[Zwergkaninchen] schweigt.]

Danach #iaword[Maus].

#insert-a-word[A #iaword[eins]

#insert-a-word[B #iaword[zwei]]

C #iaword[drei]]
