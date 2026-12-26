// Zufallszahlen für simulierte Messfehler: Kongruenzgenerator nach Park und
// Miller (Modul 2^31 - 1, Faktor 48271).

/// Liefert `count` Zahlen aus [-1, 1). Gleicher Schlüssel und Startwert
/// ergeben dieselben Zahlen.
///
/// - count (int): Anzahl
/// - key (str): Kennzeichen der Messreihe, damit jede Reihe eigene Zahlen bekommt
/// - seed (int): Startwert
/// -> array
#let random-deviations(count, key, seed) = {
  let modulus = 2147483647
  let state = calc.rem-euclid(seed * 7919 + 23362, modulus)
  for byte in array(bytes(key)) { state = calc.rem(state * 257 + byte + 1, modulus) }
  // Die Null ist der einzige Wert, bei dem der Generator stehen bliebe
  if state == 0 { state = 1 }
  let numbers = ()
  for _ in range(count) {
    for _ in range(3) { state = calc.rem(state * 48271, modulus) }
    numbers.push(2 * state / modulus - 1)
  }
  numbers
}
