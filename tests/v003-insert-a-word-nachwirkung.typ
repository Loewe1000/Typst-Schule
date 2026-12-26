// `show-solution` und `uniform-gaps` gelten nur im eigenen Block, nicht für
// Lücken dahinter und nicht für den äußeren Block nach einem inneren.
// erwartet: Hund
// nicht: Maus
// nicht: Kuh
#import "@schule/insert-a-word:0.0.3": insert-a-word, iaword
#set page(width: 14cm, height: auto)

#insert-a-word(hide-words: true, show-solution: true, uniform-gaps: true)[Der #iaword[Hund] bellt.]

Danach #iaword[Maus].

#insert-a-word(hide-words: true)[
  #insert-a-word(hide-words: true, show-solution: true)[Das #iaword[Pferd] wiehert.]
  Die #iaword[Kuh] muht.
]
