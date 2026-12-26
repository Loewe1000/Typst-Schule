// informatik 0.0.2: Leerzeichen in Binärzahlen verschoben die Stellenwerte
// (330 statt 170), ein Text ohne Buchstaben brach text-to-blocks ab.
// erwartet: B 170 10 13
// erwartet: T \[\] HAL LO
// erwartet: C KDOOR HALLO SZOOL
#import "@schule/informatik:0.0.2": *

B #bin2dec("1010 1010") #bin2dec("1010") #bin2dec(1101)

T [#text-to-blocks("123")] #text-to-blocks("HALLO", block-size: 3)

C #caesar(key: 3)("HALLO") #caesar(key: 3)("KDOOR", true) #atbash()("HALLO")
