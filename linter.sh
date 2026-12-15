#!/usr/bin/env bash

FILE="${1:-NumberCalculator.java}"

if [ ! -f "$FILE" ]; then
    echo "Datei '$FILE' nicht gefunden."
    exit 1
fi

errors=0
line_num=0

while IFS= read -r line; do
    line_num=$((line_num + 1))

    # Kommentare und Leerzeilen überspringen
    trimmed=$(echo "$line" | sed 's/^[[:space:]]*//')
    if [ -z "$trimmed" ] || [[ "$trimmed" == //* ]] || [[ "$trimmed" == \** ]] || [[ "$trimmed" == /* ]]; then
        continue
    fi

    # 1. camelCase: Unterstriche in Variablen-/Methodennamen vermeiden
    if echo "$line" | grep -qE '[a-z]+_[a-zA-Z0-9]+'; then
        echo "Zeile $line_num: Unterstrich gefunden (eher camelCase nutzen): $trimmed"
        errors=$((errors + 1))
    fi

    # 2. Leerzeichen um =, ==, +, - (außerhalb von Strings)
    code_only=$(echo "$line" | sed 's/"[^"]*"//g')
    if echo "$code_only" | grep -qE '[^[:space:]]=|=[[:space:]]*$|[^[:space:]]==|==[^[:space:]]|[^[:space:]]\+|[^[:space:]]-'; then
        echo "Zeile $line_num: Fehlendes Leerzeichen um Operator: $trimmed"
        errors=$((errors + 1))
    fi

    # 3. Geschweifte Klammer '{' nicht direkt nach einem Wort/Klammer ohne Leerzeichen
    if echo "$code_only" | grep -qE '[^[:space:]]\{'; then
        echo "Zeile $line_num: Leerzeichen vor '{' fehlt: $trimmed"
        errors=$((errors + 1))
    fi
done < "$FILE"

if [ "$errors" -gt 0 ]; then
    echo "Gefundene Probleme: $errors"
    exit 1
fi

echo "Alles sieht gut aus – keine Regelverstöße gefunden."
exit 0
