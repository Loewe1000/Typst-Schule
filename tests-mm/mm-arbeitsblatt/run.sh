#!/usr/bin/env bash
# Tests fuer mm-arbeitsblatt (Pakete aus preview/ per Symlink). Aufruf: bash run.sh [muster]
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
TYPST="${TYPST:-/opt/homebrew/bin/typst}"
ok=0; fehl=0
for datei in "$DIR"/*${1:-}*.typ; do
  name="$(basename "$datei" .typ)"; pdf="$TMP/$name.pdf"
  ausgabe="$($TYPST compile --root "$DIR" "$datei" "$pdf" 2>&1)"; status=$?
  probleme=()
  erwarteter_fehler="$(sed -n 's|^// fehler: ||p' "$datei")"
  if [ -n "$erwarteter_fehler" ]; then
    if [ $status -eq 0 ]; then probleme+=("kompiliert, erwartet war der Fehler: $erwarteter_fehler")
    elif ! grep -qF -- "$erwarteter_fehler" <<<"$ausgabe"; then probleme+=("falscher Fehler: $(grep -m1 '^error' <<<"$ausgabe")"); fi
  elif [ $status -ne 0 ]; then probleme+=("$(grep -m1 '^error' <<<"$ausgabe")")
  else
    text="$(pdftotext -layout "$pdf" - | tr -s ' ')"
    while IFS= read -r m; do grep -qE -- "$m" <<<"$text" || probleme+=("fehlt: $m"); done < <(sed -n 's|^// erwartet: ||p' "$datei")
    while IFS= read -r m; do grep -qE -- "$m" <<<"$text" && probleme+=("unerwartet: $m"); done < <(sed -n 's|^// nicht: ||p' "$datei")
  fi
  if [ ${#probleme[@]} -eq 0 ]; then ok=$((ok+1)); echo "ok    $name"; else fehl=$((fehl+1)); echo "FEHL  $name"; printf '        %s\n' "${probleme[@]}"; fi
done
echo; echo "$ok bestanden, $fehl fehlgeschlagen"
