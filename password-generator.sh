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
DEFAULT_LENGTH=50

# --- Interface ---
clear
echo "=========================================="
echo "   Générateur de mot de passe hors ligne "
echo "=========================================="
echo ""

# --- Longueur ---
read -p "Longueur du mot de passe [défaut: ${DEFAULT_LENGTH}]: " length
length=${length:-$DEFAULT_LENGTH}

if ! [[ "$length" =~ ^[1-9][0-9]*$ ]]; then
    echo "Erreur : la longueur doit être un entier positif."
    exit 1
fi

# --- Caractères spéciaux ---
echo ""
echo "Caractères spéciaux par défaut : ${DEFAULT_SPECIAL}"
read -p "Modifier les caractères spéciaux ? (o/N): " modify

if [[ "$modify" =~ ^[oO]$ ]]; then
    read -p "Entrez les caractères spéciaux à utiliser : " special
else
    special=$DEFAULT_SPECIAL
fi

# --- Construction du charset ---
# On place '-' à la fin pour éviter l'interprétation comme range par tr
special_tr=$(printf '%s' "$special" | tr -d '-')
special_tr="${special_tr}-"
charset="${LOWERCASE}${UPPERCASE}${DIGITS}${special_tr}"

# --- Génération ---
# /dev/urandom pour l'aléatoire cryptographiquement sûr
password=$(head -c 4096 /dev/urandom | tr -dc "$charset" | head -c "$length")

# --- Affichage ---
echo ""
echo "=========================================="
echo "         Mot de passe généré :"
echo "=========================================="
echo ""
echo "  ${password}"
echo ""
echo "=========================================="
echo ""
echo "Pour copier : sélectionnez le mot de passe à la souris,"
echo "puis faites Ctrl+Shift+C (ou Cmd+C sur macOS)."
echo ""

# Garder le terminal ouvert quand lancé depuis un raccourci du menu
trap '' INT
read -p "Appuyez sur Entrée pour fermer ce terminal..."
