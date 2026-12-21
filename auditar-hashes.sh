#!/bin/sh
# (R) hackingyseguridad.com 2026
# Ataque de diccionario con hashcat (modo 500 = MD5-crypt $1$)
# Prueba varios diccionarios uno detrás de otro hasta encontrar coincidencia.
#
# Uso: ./crack.sh '<hash_a_auditar>'
# es imporante entrecomillar el hash 
# por ejemplo:   sh hash.sh '$1$$JCuAh4K4tCYDrbQH5kM3J.'


HASH="$1"
DICCIONARIOS="claves0.txt claves.txt claves2.txt diccionario.txt"

if [ -z "$HASH" ]; then
    echo "Uso: $0 '<hash>'"
    exit 1
fi

if ! command -v hashcat >/dev/null 2>&1; then
    echo "Falta hashcat: sudo apt install hashcat"
    exit 1
fi

echo "$HASH" > hash.txt

for DICC in $DICCIONARIOS; do
    if [ ! -f "$DICC" ]; then
        echo ">> Aviso: no encuentro $DICC, lo salto"
        continue
    fi

    echo ">> Probando con $DICC ..."
    hashcat -m 500 -a 0 hash.txt "$DICC"

    # Si ya hay resultado, no hace falta seguir con el resto
    if hashcat -m 500 hash.txt --show | grep -q ':'; then
        echo ">> ¡Encontrado! Deteniendo prueba de diccionarios."
        break
    fi
done

echo
echo "Resultado final:"
hashcat -m 500 hash.txt --show


