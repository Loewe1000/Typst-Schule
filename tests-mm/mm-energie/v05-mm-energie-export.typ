// Exportiert wird nur `energy-sketch`; Helfer und CeTZ bleiben im Paket.
// erwartet: Namen: energy-sketch\.
#import "@preview/mm-energie:0.5.0" as es

Namen: #dictionary(es).keys().sorted().join(", ").
