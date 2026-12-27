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
has_previous=false

while true; do
    # --- Interface ---
    clear
    printf '%b\n' "${CYAN}==========================================${RESET}"
    printf '%b\n' "${CYAN}${BOLD}   Générateur de mot de passe hors ligne ${RESET}"
    printf '%b\n' "${CYAN}==========================================${RESET}"
    printf '\n'

    # --- Longueur ---
    if [ "$has_previous" = true ]; then
        read -p "Utiliser la même longueur (${length}) ? (o/Entrée = oui, N = modifier) : " reuse_length
        if [[ "$reuse_length" =~ ^[nN]$ ]]; then
            read -p "Nouvelle longueur [précédente : ${length}] : " new_length
            length=${new_length:-$length}
        fi
    else
        printf '%b\n' "${BOLD}Longueur par défaut : ${DEFAULT_LENGTH}${RESET}"
        read -p "Utiliser la longueur par défaut ? (o/Entrée = oui, N = modifier) : " use_default
        if [[ "$use_default" =~ ^[nN]$ ]]; then
            read -p "Nouvelle longueur (nombre) : " length
        else
            length=$DEFAULT_LENGTH
        fi
    fi

    if ! [[ "$length" =~ ^[1-9][0-9]*$ ]]; then
        printf '%b\n' "${RED}Erreur : la longueur doit être un entier positif.${RESET}"
        exit 1
    fi

    # --- Caractères spéciaux ---
    printf '\n'
    if [ "$has_previous" = true ]; then
        read -p "Utiliser les mêmes caractères spéciaux (${special}) ? (o/Entrée = oui, N = modifier) : " reuse_special
        if [[ "$reuse_special" =~ ^[nN]$ ]]; then
            read -e -i "$special" -p "Nouveaux caractères spéciaux (Entrée pour conserver) : " special
        fi
    else
        printf '%b\n' "${BOLD}Caractères spéciaux par défaut : ${DEFAULT_SPECIAL}${RESET}"
        read -p "Utiliser les caractères spéciaux par défaut ? (o/Entrée = oui, N = modifier) : " use_default_special
        if [[ "$use_default_special" =~ ^[nN]$ ]]; then
            read -e -i "$special" -p "Caractères spéciaux (Entrée pour conserver) : " special
        else
            special=$DEFAULT_SPECIAL
        fi
    fi

    # --- Construction du charset ---
    charset="${LOWERCASE}${UPPERCASE}${DIGITS}${special}"
    tr_charset=$(printf '%s' "$charset" | tr -d '-')
    if [[ "$charset" == *-* ]]; then
        tr_charset="${tr_charset}-"
    fi

    # --- Génération ---
    # /dev/urandom pour l'aléatoire cryptographiquement sûr
    password=
    while [ "${#password}" -lt "$length" ]; do
        chunk=$(head -c 4096 /dev/urandom | tr -dc "$tr_charset")
        password="${password}${chunk}"
    done
    password=${password:0:$length}

    # --- Affichage ---
    trap '' INT
    printf '\n'
    printf '%b\n' "${CYAN}==========================================${RESET}"
    printf '%b\n' "${GREEN}${BOLD}         Mot de passe généré :${RESET}"
    printf '%b\n' "${CYAN}==========================================${RESET}"
    printf '\n'
    printf '%b  %s%b\n' "$BOLD" "$password" "$RESET"
    printf '\n'
    printf '%b\n' "${CYAN}==========================================${RESET}"
    printf '\n'
    if copy_password; then
        printf '%b\n' "${GREEN}Mot de passe copié dans le presse-papiers.${RESET}"
    else
        printf '%b\n' "${ORANGE}Copie automatique indisponible : sélectionnez le mot de passe${RESET}"
        printf '%b\n' "${ORANGE}puis faites Ctrl+Shift+C (ou Cmd+C sur macOS).${RESET}"
    fi
    printf '\n'
    read -p "Générer un autre mot de passe ? (o/Entrée = oui, n = non) : " another

    if [[ ! "$another" =~ ^[nN]$ ]]; then
        has_previous=true
        trap - INT
        continue
    fi
    break
done

# Garder le terminal ouvert quand lancé depuis un raccourci du menu
read -p "Appuyez sur Entrée pour fermer ce terminal..."
