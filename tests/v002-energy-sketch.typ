// energy-sketch 0.0.1 und 0.0.2 brachen mit CeTZ 0.3.1 bei jedem Aufruf ab.
// erwartet: EINS
// erwartet: ZWEI
#import "@schule/energy-sketch:0.0.1" as eins
#import "@schule/energy-sketch:0.0.2" as zwei
#eins.energy-sketch(("EINS", "B"))
#zwei.energy-sketch(("ZWEI", "B"))
