#!/bin/sh
# auditar-hashes.sh - auditoria defensiva de hashes tipo /etc/passwd o /etc/shadow
# Uso: ./auditar-hashes.sh [fichero]     (por defecto: passwd.txt)
# No crackea nada: solo clasifica el algoritmo, la sal y las cuentas UID 0.
# Shell antiguo y simple: sin arrays ni [[ ]].

fichero=${1:-passwd.txt}

if [ ! -f "$fichero" ]; then
    echo "No existe el fichero: $fichero" >&2
    echo "Uso: $0 [fichero]" >&2
    exit 1
fi

total=0
debiles=0
uid0=0

# IFS=: separa usuario:hash:uid:gid:gecos:home:shell
# Si la linea es solo un hash, usuario queda con el hash y el resto vacio.
while IFS=: read -r usuario hash uid gid gecos home shell || [ -n "$usuario" ]; do
    # Saltar lineas vacias y comentarios
    case "$usuario" in
        ''|'#'*) continue ;;
    esac

    # Linea con solo el hash (sin dos puntos)
    if [ -z "$hash" ]; then
        hash=$usuario
        usuario='(sin usuario)'
    fi

    total=$((total + 1))

    case "$hash" in
        '$1$$'*)
            algo='MD5-crypt ($1$), SIN SAL'
            nivel='DEBIL: migrar a yescrypt ($y$) o SHA-512-crypt ($6$) con sal'
            debiles=$((debiles + 1))
            ;;
        '$1$'*)
            algo='MD5-crypt ($1$), con sal'
            nivel='DEBIL: algoritmo obsoleto, migrar a yescrypt o SHA-512-crypt'
            debiles=$((debiles + 1))
            ;;
        '$5$'*)
            algo='SHA-256-crypt ($5$)'
            nivel='Aceptable, mejor yescrypt ($y$)'
            ;;
        '$6$'*)
            algo='SHA-512-crypt ($6$)'
            nivel='Aceptable, mejor yescrypt ($y$)'
            ;;
        '$y$'*)
            algo='yescrypt ($y$)'
            nivel='Correcto'
            ;;
        '$2a$'*|'$2b$'*|'$2y$'*)
            algo='bcrypt ($2b$)'
            nivel='Correcto'
            ;;
        '$argon2'*)
            algo='Argon2'
            nivel='Correcto'
            ;;
        'x'|'*'|'!'|'')
            algo='sin hash en esta linea (esta en /etc/shadow o cuenta bloqueada)'
            nivel='Sin valorar'
            ;;
        *)
            algo='desconocido'
            nivel='Revisar a mano'
            ;;
    esac

    echo "Usuario : $usuario"
    echo "  Hash  : $algo"
    echo "  Estado: $nivel"

    if [ "$uid" = "0" ]; then
        uid0=$((uid0 + 1))
        if [ "$usuario" != "root" ]; then
            echo "  ALERTA: UID 0 con nombre distinto de root (privilegios totales)"
        else
            echo "  UID 0 (root)"
        fi
    fi
    if [ -n "$shell" ]; then
        echo "  Shell : $shell"
    fi
    echo ""
done < "$fichero"

echo "Resumen: $total lineas revisadas, $debiles con hash debil, UID 0 en $uid0."
if [ "$debiles" -gt 0 ]; then
    echo "Accion: forzar cambio de contrasena y regenerar el hash con un algoritmo moderno y sal aleatoria por usuario."
fi
