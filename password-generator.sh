#!/usr/bin/env bash
#
# simple-offline-password-generator
# Générateur de mot de passe hors ligne pour Linux
# Respecte la méthode KISS (Keep It Simple, Stupid)
#

set -euo pipefail

# --- Ensembles de caractères ---
LOWERCASE='abcdefghijklmnopqrstuvwxyz'
UPPERCASE='ABCDEFGHIJKLMNOPQRSTUVWXYZ'
DIGITS='0123456789'
DEFAULT_SPECIAL='+/*-=$@!?~#|'
DEFAULT_LENGTH=16

# --- Couleurs ---
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    RESET='\033[0m'
    BOLD='\033[1m'
    CYAN='\033[0;36m'
    GREEN='\033[0;32m'
    ORANGE='\033[0;33m'
    RED='\033[0;31m'
else
    RESET=''
    BOLD=''
    CYAN=''
    GREEN=''
    ORANGE=''
    RED=''
fi

declare -A STRINGS=()

detect_language() {
    local locale=${LANGUAGE:-${LC_ALL:-${LC_MESSAGES:-${LANG:-en}}}}
    locale=${locale%%:*}
    locale=${locale%%.*}
    locale=${locale%%@*}
    locale=${locale%%_*}
    locale=${locale,,}
    case "$locale" in
        en|fr|it|de|es|pt) LANG_CODE=$locale ;;
        *) LANG_CODE=en ;;
    esac
    case "$LANG_CODE" in
        en)
            RESET_LENGTH_LABEL=", R = reset to $DEFAULT_LENGTH"
            RESET_SPECIAL_LABEL=', R = reset to '"$DEFAULT_SPECIAL"
            ;;
        fr)
            RESET_LENGTH_LABEL=", R = réinitialiser à $DEFAULT_LENGTH"
            RESET_SPECIAL_LABEL=', R = réinitialiser à '"$DEFAULT_SPECIAL"
            ;;
        it)
            RESET_LENGTH_LABEL=", R = reset a $DEFAULT_LENGTH"
            RESET_SPECIAL_LABEL=', R = reset a '"$DEFAULT_SPECIAL"
            ;;
        de)
            RESET_LENGTH_LABEL=", R = auf $DEFAULT_LENGTH zurücksetzen"
            RESET_SPECIAL_LABEL=', R = auf '"$DEFAULT_SPECIAL"' zurücksetzen'
            ;;
        es)
            RESET_LENGTH_LABEL=", R = restablecer a $DEFAULT_LENGTH"
            RESET_SPECIAL_LABEL=', R = restablecer a '"$DEFAULT_SPECIAL"
            ;;
        pt)
            RESET_LENGTH_LABEL=", R = redefinir para $DEFAULT_LENGTH"
            RESET_SPECIAL_LABEL=', R = redefinir para '"$DEFAULT_SPECIAL"
            ;;
    esac
}

load_translations() {
    STRINGS=(
        [title]='Offline password generator'
        [default_length]='Default length: %s'
        [use_default_length]='Use the default length? (y/Enter = yes, N = modify%s): '
        [new_length]='New length (number): '
        [reuse_length]='Use the same length (%s)? (y/Enter = yes, N = modify%s): '
        [new_length_previous]='New length [previous: %s]: '
        [error_length]='Error: password length must be a positive integer.'
        [default_special]='Default special characters: %s'
        [use_default_special]='Use the default special characters? (y/Enter = yes, N = modify%s): '
        [special_field]='Special characters (Enter to keep): '
        [reuse_special]='Use the same special characters (%s)? (y/Enter = yes, N = modify%s): '
        [new_special]='New special characters (Enter to keep): '
        [generated]='Password generated:'
        [copied]='Password copied to the clipboard.'
        [copy_unavailable]='Automatic copy unavailable: select the password'
        [copy_manual]='then press Ctrl+Shift+C (or Cmd+C on macOS).'
        [another]='Generate another password? (y/Enter = yes, N = no): '
        [close_terminal]='Press Enter to close this terminal...'
    )

    case "$LANG_CODE" in
        fr)
            STRINGS[title]='Générateur de mot de passe hors ligne'
            STRINGS[default_length]='Longueur par défaut : %s'
            STRINGS[use_default_length]='Utiliser la longueur par défaut ? (o/Entrée = oui, N = modifier%s) : '
            STRINGS[new_length]='Nouvelle longueur (nombre) : '
            STRINGS[reuse_length]='Utiliser la même longueur (%s) ? (o/Entrée = oui, N = modifier%s) : '
            STRINGS[new_length_previous]='Nouvelle longueur [précédente : %s] : '
            STRINGS[error_length]='Erreur : la longueur doit être un entier positif.'
            STRINGS[default_special]='Caractères spéciaux par défaut : %s'
            STRINGS[use_default_special]='Utiliser les caractères spéciaux par défaut ? (o/Entrée = oui, N = modifier%s) : '
            STRINGS[special_field]='Caractères spéciaux (Entrée pour conserver) : '
            STRINGS[reuse_special]='Utiliser les mêmes caractères spéciaux (%s) ? (o/Entrée = oui, N = modifier%s) : '
            STRINGS[new_special]='Nouveaux caractères spéciaux (Entrée pour conserver) : '
            STRINGS[generated]='Mot de passe généré :'
            STRINGS[copied]='Mot de passe copié dans le presse-papiers.'
            STRINGS[copy_unavailable]='Copie automatique indisponible : sélectionnez le mot de passe'
            STRINGS[copy_manual]='puis faites Ctrl+Shift+C (ou Cmd+C sur macOS).'
            STRINGS[another]='Générer un autre mot de passe ? (o/Entrée = oui, n = non) : '
            STRINGS[close_terminal]='Appuyez sur Entrée pour fermer ce terminal...'
            ;;
        it)
            STRINGS[title]='Generatore di password offline'
            STRINGS[default_length]='Lunghezza predefinita: %s'
            STRINGS[use_default_length]='Usare la lunghezza predefinita? (s/Invio = sì, N = modifica%s): '
            STRINGS[new_length]='Nuova lunghezza (numero): '
            STRINGS[reuse_length]='Usare la stessa lunghezza (%s)? (s/Invio = sì, N = modifica%s): '
            STRINGS[new_length_previous]='Nuova lunghezza [precedente: %s]: '
            STRINGS[error_length]='Errore: la lunghezza della password deve essere un numero intero positivo.'
            STRINGS[default_special]='Caratteri speciali predefiniti: %s'
            STRINGS[use_default_special]='Usare i caratteri speciali predefiniti? (s/Invio = sì, N = modifica%s): '
            STRINGS[special_field]='Caratteri speciali (Invio per mantenere): '
            STRINGS[reuse_special]='Usare gli stessi caratteri speciali (%s)? (s/Invio = sì, N = modifica%s): '
            STRINGS[new_special]='Nuovi caratteri speciali (Invio per mantenere): '
            STRINGS[generated]='Password generata:'
            STRINGS[copied]='Password copiata negli appunti.'
            STRINGS[copy_unavailable]='Copia automatica non disponibile: selezionare la password'
            STRINGS[copy_manual]='premere poi Ctrl+Shift+C (o Cmd+C su macOS).'
            STRINGS[another]="Generare un'altra password? (s/Invio = sì, N = no): "
            STRINGS[close_terminal]='Premere Invio per chiudere questo terminale...'
            ;;
        de)
            STRINGS[title]='Offline-Passwortgenerator'
            STRINGS[default_length]='Standardlänge: %s'
            STRINGS[use_default_length]='Standardlänge verwenden? (j/Eingabe = ja, N = ändern%s): '
            STRINGS[new_length]='Neue Länge (Zahl): '
            STRINGS[reuse_length]='Dieselbe Länge verwenden (%s)? (j/Eingabe = ja, N = ändern%s): '
            STRINGS[new_length_previous]='Neue Länge [bisherige: %s]: '
            STRINGS[error_length]='Fehler: Die Passwortlänge muss eine positive ganze Zahl sein.'
            STRINGS[default_special]='Standard-Sonderzeichen: %s'
            STRINGS[use_default_special]='Standard-Sonderzeichen verwenden? (j/Eingabe = ja, N = ändern%s): '
            STRINGS[special_field]='Sonderzeichen (Eingabe zum Behalten): '
            STRINGS[reuse_special]='Dieselben Sonderzeichen verwenden (%s)? (j/Eingabe = ja, N = ändern%s): '
            STRINGS[new_special]='Neue Sonderzeichen (Eingabe zum Behalten): '
            STRINGS[generated]='Passwort generiert:'
            STRINGS[copied]='Passwort in die Zwischenablage kopiert.'
            STRINGS[copy_unavailable]='Automatische Kopie nicht verfügbar: Passwort auswählen'
            STRINGS[copy_manual]='dann Strg+Umschalt+C drücken (oder Cmd+C auf macOS).'
            STRINGS[another]='Noch ein Passwort generieren? (j/Eingabe = ja, N = nein): '
            STRINGS[close_terminal]='Eingabe drücken, um dieses Terminal zu schließen...'
            ;;
        es)
            STRINGS[title]='Generador de contraseñas sin conexión'
            STRINGS[default_length]='Longitud predeterminada: %s'
            STRINGS[use_default_length]='¿Usar la longitud predeterminada? (s/Intro = sí, N = modificar%s): '
            STRINGS[new_length]='Nueva longitud (número): '
            STRINGS[reuse_length]='¿Usar la misma longitud (%s)? (s/Intro = sí, N = modificar%s): '
            STRINGS[new_length_previous]='Nueva longitud [anterior: %s]: '
            STRINGS[error_length]='Error: la longitud de la contraseña debe ser un número entero positivo.'
            STRINGS[default_special]='Caracteres especiales predeterminados: %s'
            STRINGS[use_default_special]='¿Usar los caracteres especiales predeterminados? (s/Intro = sí, N = modificar%s): '
            STRINGS[special_field]='Caracteres especiales (Intro para mantener): '
            STRINGS[reuse_special]='¿Usar los mismos caracteres especiales (%s)? (s/Intro = sí, N = modificar%s): '
            STRINGS[new_special]='Nuevos caracteres especiales (Intro para mantener): '
            STRINGS[generated]='Contraseña generada:'
            STRINGS[copied]='Contraseña copiada al portapapeles.'
            STRINGS[copy_unavailable]='Copia automática no disponible: seleccione la contraseña'
            STRINGS[copy_manual]='luego pulse Ctrl+Mayús+C (o Cmd+C en macOS).'
            STRINGS[another]='¿Generar otra contraseña? (s/Intro = sí, N = no): '
            STRINGS[close_terminal]='Pulse Intro para cerrar esta terminal...'
            ;;
        pt)
            STRINGS[title]='Gerador de senhas offline'
            STRINGS[default_length]='Comprimento padrão: %s'
            STRINGS[use_default_length]='Usar o comprimento padrão? (s/Enter = sim, N = modificar%s): '
            STRINGS[new_length]='Novo comprimento (número): '
            STRINGS[reuse_length]='Usar o mesmo comprimento (%s)? (s/Enter = sim, N = modificar%s): '
            STRINGS[new_length_previous]='Novo comprimento [anterior: %s]: '
            STRINGS[error_length]='Erro: o comprimento da senha deve ser um número inteiro positivo.'
            STRINGS[default_special]='Caracteres especiais padrão: %s'
            STRINGS[use_default_special]='Usar os caracteres especiais padrão? (s/Enter = sim, N = modificar%s): '
            STRINGS[special_field]='Caracteres especiais (Enter para manter): '
            STRINGS[reuse_special]='Usar os mesmos caracteres especiais (%s)? (s/Enter = sim, N = modificar%s): '
            STRINGS[new_special]='Novos caracteres especiais (Enter para manter): '
            STRINGS[generated]='Senha gerada:'
            STRINGS[copied]='Senha copiada para a área de transferência.'
            STRINGS[copy_unavailable]='Cópia automática indisponível: selecione a senha'
            STRINGS[copy_manual]='depois pressione Ctrl+Shift+C (ou Cmd+C no macOS).'
            STRINGS[another]='Gerar outra senha? (s/Enter = sim, N = não): '
            STRINGS[close_terminal]='Pressione Enter para fechar este terminal...'
            ;;
    esac
}

t() {
    local key=$1
    shift
    local format=${STRINGS[$key]:-}
    if [ -z "$format" ]; then
        format=$key
    fi
    printf -v format "$format" "$@"
    printf '%s' "$format"
}

prompt() {
    local key=$1
    shift
    printf '%b' "${BOLD}$(t "$key" "$@")${RESET}"
}

detect_language
load_translations

copy_password() {
    if [ "${XDG_SESSION_TYPE:-}" = "wayland" ] && command -v wl-copy >/dev/null 2>&1; then
        printf '%s' "$password" | wl-copy
    elif command -v xclip >/dev/null 2>&1; then
        printf '%s' "$password" | xclip -selection clipboard
    elif command -v xsel >/dev/null 2>&1; then
        printf '%s' "$password" | xsel --clipboard --input
    elif command -v wl-copy >/dev/null 2>&1; then
        printf '%s' "$password" | wl-copy
    else
        return 1
    fi
}

special=$DEFAULT_SPECIAL
length=$DEFAULT_LENGTH
has_previous=false

while true; do
    reset_length=
    reset_special=
    if [ "$length" != "$DEFAULT_LENGTH" ]; then
        reset_length=$RESET_LENGTH_LABEL
    fi
    if [ "$special" != "$DEFAULT_SPECIAL" ]; then
        reset_special=$RESET_SPECIAL_LABEL
    fi
    clear
    printf '%b\n' "${CYAN}==========================================${RESET}"
    printf '%b\n' "${CYAN}${BOLD}   $(t title)${RESET}"
    printf '%b\n' "${CYAN}==========================================${RESET}"
    printf '\n'

    if [ "$has_previous" = true ]; then
        read -p "$(prompt reuse_length "$length" "$reset_length")" reuse_length
        if [[ "$reuse_length" =~ ^[rR]$ ]] && [ "$length" != "$DEFAULT_LENGTH" ]; then
            length=$DEFAULT_LENGTH
        elif [[ "$reuse_length" =~ ^[nN]$ ]]; then
            read -p "$(prompt new_length_previous "$length")" new_length
            length=${new_length:-$length}
        fi
    else
        printf '%b\n' "${BOLD}$(t default_length "$DEFAULT_LENGTH")${RESET}"
        read -p "$(prompt use_default_length "$reset_length")" use_default
        if [[ "$use_default" =~ ^[rR]$ ]] && [ "$length" != "$DEFAULT_LENGTH" ]; then
            length=$DEFAULT_LENGTH
        elif [[ "$use_default" =~ ^[nN]$ ]]; then
            read -p "$(prompt new_length)" length
        else
            length=$DEFAULT_LENGTH
        fi
    fi

    if ! [[ "$length" =~ ^[1-9][0-9]*$ ]]; then
        printf '%b\n' "${RED}$(t error_length)${RESET}"
        exit 1
    fi

    printf '\n'
    if [ "$has_previous" = true ]; then
        read -p "$(prompt reuse_special "$special" "$reset_special")" reuse_special
        if [[ "$reuse_special" =~ ^[rR]$ ]] && [ "$special" != "$DEFAULT_SPECIAL" ]; then
            special=$DEFAULT_SPECIAL
        elif [[ "$reuse_special" =~ ^[nN]$ ]]; then
            read -e -i "$special" -p "$(prompt new_special)" special
        fi
    else
        printf '%b\n' "${BOLD}$(t default_special "$DEFAULT_SPECIAL")${RESET}"
        read -p "$(prompt use_default_special "$reset_special")" use_default_special
        if [[ "$use_default_special" =~ ^[rR]$ ]] && [ "$special" != "$DEFAULT_SPECIAL" ]; then
            special=$DEFAULT_SPECIAL
        elif [[ "$use_default_special" =~ ^[nN]$ ]]; then
            read -e -i "$special" -p "$(prompt special_field)" special
        else
            special=$DEFAULT_SPECIAL
        fi
    fi

    charset="${LOWERCASE}${UPPERCASE}${DIGITS}${special}"
    tr_charset=$(printf '%s' "$charset" | tr -d '-')
    if [[ "$charset" == *-* ]]; then
        tr_charset="${tr_charset}-"
    fi

    password=
    while [ "${#password}" -lt "$length" ]; do
        chunk=$(head -c 4096 /dev/urandom | tr -dc "$tr_charset")
        password="${password}${chunk}"
    done
    password=${password:0:$length}

    trap '' INT
    printf '\n'
    printf '%b\n' "${CYAN}==========================================${RESET}"
    printf '%b\n' "${GREEN}${BOLD}         $(t generated)${RESET}"
    printf '%b\n' "${CYAN}==========================================${RESET}"
    printf '\n'
    printf '%b  %s%b\n' "$BOLD" "$password" "$RESET"
    printf '\n'
    printf '%b\n' "${CYAN}==========================================${RESET}"
    printf '\n'
    if copy_password; then
        printf '%b\n' "${GREEN}$(t copied)${RESET}"
    else
        printf '%b\n' "${ORANGE}$(t copy_unavailable)${RESET}"
        printf '%b\n' "${ORANGE}$(t copy_manual)${RESET}"
    fi
    printf '\n'
    read -p "$(prompt another)" another

    if [[ ! "$another" =~ ^[nN]$ ]]; then
        has_previous=true
        trap - INT
        continue
    fi
    break
done

read -p "$(prompt close_terminal)"
