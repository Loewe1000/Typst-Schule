// fehler: mm-arbeitsblatt.qty: `per: "strich"` ist kein gültiger Wert
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T])
#qty("5", "m/s", per: "strich")
