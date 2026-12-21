#!/bin/sh
# (R) hackingyseguridad.com 2026
# Ataque de diccionario con John the Ripper (sin OpenCL, corre en CPU pura)
#
# Uso: ./crack2.sh '<hash>'
# por ej.:  ./crack2.sh  '$1$$JCuAh4K4tCYDrbQH5kM3J.'

HASH="$1"
DICCIONARIOS="claves0.txt claves.txt claves2.txt diccionario.txt"

if [ -z "$HASH" ]; then
    echo "Uso: $0 '<hash>'"
    exit 1
fi

if ! command -v john >/dev/null 2>&1; then
    echo "Falta john: sudo apt install john"
    exit 1
fi

echo "$HASH" > hash.txt

for DICC in $DICCIONARIOS; do
    if [ ! -f "$DICC" ]; then
        echo ">> Aviso: no encuentro $DICC, lo salto"
        continue
    fi
    echo ">> Probando con $DICC ..."
    john --wordlist="$DICC" hash.txt
done

echo
echo "Resultado final:"
john --show hash.txt
