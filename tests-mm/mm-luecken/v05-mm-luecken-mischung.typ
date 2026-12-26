// mm-luecken 0.5.0: Die Mischung ist fest; `reset-iaword` wiederholt sie.
// erwartet: b c a
// erwartet: e f d
// erwartet: h i g
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#set page(width: 14cm, height: auto)
#insert-a-word[#iaword[a] #iaword[b] #iaword[c]]
#reset-iaword()
#insert-a-word[#iaword[d] #iaword[e] #iaword[f]]
#reset-iaword()
#insert-a-word[#iaword[g] #iaword[h] #iaword[i]]
