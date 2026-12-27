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
    PURPLE='\033[0;35m'
else
    RESET=''
    BOLD=''
    CYAN=''
    GREEN=''
    ORANGE=''
    RED=''
    PURPLE=''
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
        [strength_label]='Estimated crack time (Hive Systems): %s'
        [strength_source]='Source: Hive Systems - 12× RTX 5090, bcrypt cost 10'
        [scale_label]='Severity scale (▶ = current category):'
        [scale_instant]='Purple: instant'
        [scale_red]='Red: less than 2 years'
        [scale_orange]='Orange: 2 years to less than 5 billion years'
        [scale_green]='Green: 5 billion years or more'
        [time_instant]='instant'
        [time_minutes]='minutes'
        [time_hours]='hours'
        [time_days]='days'
        [time_day]='day'
        [time_months]='months'
        [time_week]='week'
        [time_weeks]='weeks'
        [time_years]='years'
        [time_year]='year'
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
            STRINGS[strength_label]='Temps de piratage estimé (Hive Systems) : %s'
            STRINGS[strength_source]='Source : Hive Systems - 12× RTX 5090, bcrypt (10)'
            STRINGS[scale_label]='Échelle de gravité (▶ = catégorie actuelle) :'
            STRINGS[scale_instant]='Violet : instantané'
            STRINGS[scale_red]='Rouge : < 2 ans'
            STRINGS[scale_orange]='Orange : 2 ans à < 5 Md ans'
            STRINGS[scale_green]='Vert : ≥ 5 Md ans'
            STRINGS[time_instant]='instantané'
            STRINGS[time_minutes]='minutes'
            STRINGS[time_hours]='heures'
            STRINGS[time_days]='jours'
            STRINGS[time_day]='jour'
            STRINGS[time_months]='mois'
            STRINGS[time_week]='semaine'
            STRINGS[time_weeks]='semaines'
            STRINGS[time_years]='ans'
            STRINGS[time_year]='an'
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
            STRINGS[strength_label]='Tempo di attacco stimato (Hive Systems): %s'
            STRINGS[strength_source]='Fonte: Hive Systems - 12× RTX 5090, bcrypt (10)'
            STRINGS[scale_label]='Scala di gravità (▶ = categoria attuale):'
            STRINGS[scale_instant]='Viola: istantaneo'
            STRINGS[scale_red]='Rosso: < 2 anni'
            STRINGS[scale_orange]='Arancione: 2 anni a < 5 Md anni'
            STRINGS[scale_green]='Verde: ≥ 5 Md anni'
            STRINGS[time_instant]='istantaneo'
            STRINGS[time_minutes]='minuti'
            STRINGS[time_hours]='ore'
            STRINGS[time_days]='giorni'
            STRINGS[time_day]='giorno'
            STRINGS[time_months]='mesi'
            STRINGS[time_week]='settimana'
            STRINGS[time_weeks]='settimane'
            STRINGS[time_years]='anni'
            STRINGS[time_year]='anno'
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
            STRINGS[strength_label]='Geschätzte Knackzeit (Hive Systems): %s'
            STRINGS[strength_source]='Quelle: Hive Systems - 12× RTX 5090, bcrypt (10)'
            STRINGS[scale_label]='Schweregrad-Skala (▶ = aktuelle Kategorie):'
            STRINGS[scale_instant]='Violett: sofort'
            STRINGS[scale_red]='Rot: < 2 Jahre'
            STRINGS[scale_orange]='Orange: 2 Jahre bis < 5 Md Jahre'
            STRINGS[scale_green]='Grün: ≥ 5 Md Jahre'
            STRINGS[time_instant]='sofort'
            STRINGS[time_minutes]='Minuten'
            STRINGS[time_hours]='Stunden'
            STRINGS[time_days]='Tage'
            STRINGS[time_day]='Tag'
            STRINGS[time_months]='Monate'
            STRINGS[time_week]='Woche'
            STRINGS[time_weeks]='Wochen'
            STRINGS[time_years]='Jahre'
            STRINGS[time_year]='Jahr'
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
            STRINGS[strength_label]='Tiempo de descifrado estimado (Hive Systems): %s'
            STRINGS[strength_source]='Fuente: Hive Systems - 12× RTX 5090, bcrypt (10)'
            STRINGS[scale_label]='Escala de gravedad (▶ = categoría actual):'
            STRINGS[scale_instant]='Violeta: instantáneo'
            STRINGS[scale_red]='Rojo: < 2 años'
            STRINGS[scale_orange]='Naranja: 2 años a < 5 Md años'
            STRINGS[scale_green]='Verde: ≥ 5 Md años'
            STRINGS[time_instant]='instantáneo'
            STRINGS[time_minutes]='minutos'
            STRINGS[time_hours]='horas'
            STRINGS[time_days]='días'
            STRINGS[time_day]='día'
            STRINGS[time_months]='meses'
            STRINGS[time_week]='semana'
            STRINGS[time_weeks]='semanas'
            STRINGS[time_years]='años'
            STRINGS[time_year]='año'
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
            STRINGS[strength_label]='Tempo estimado de quebra (Hive Systems): %s'
            STRINGS[strength_source]='Fonte: Hive Systems - 12× RTX 5090, bcrypt (10)'
            STRINGS[scale_label]='Escala de gravidade (▶ = categoria atual):'
            STRINGS[scale_instant]='Roxo: instantâneo'
            STRINGS[scale_red]='Vermelho: < 2 anos'
            STRINGS[scale_orange]='Laranja: 2 anos a < 5 Md anos'
            STRINGS[scale_green]='Verde: ≥ 5 Md anos'
            STRINGS[time_instant]='instantâneo'
            STRINGS[time_minutes]='minutos'
            STRINGS[time_hours]='horas'
            STRINGS[time_days]='dias'
            STRINGS[time_day]='dia'
            STRINGS[time_months]='meses'
            STRINGS[time_week]='semana'
            STRINGS[time_weeks]='semanas'
            STRINGS[time_years]='anos'
            STRINGS[time_year]='ano'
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

TIME_TABLE=(
    '4|Instantané|Instantané|Instantané|Instantané|Instantané'
    '5|Instantané|Instantané|57 minutes|2 heures|4 heures'
    '6|Instantané|46 minutes|2 jours|6 jours|2 semaines'
    '7|Instantané|20 heures|4 mois|1 an|2 ans'
    '8|Instantané|3 semaines|15 ans|62 ans|164 ans'
    '9|2 heures|2 ans|791 ans|3k ans|11k ans'
    '10|1 jour|40 ans|41k ans|238k ans|803k ans'
    '11|1 semaine|1k ans|2M ans|14M ans|56M ans'
    '12|3 mois|27k ans|111M ans|917M ans|3Md ans'
    '13|3 ans|705k ans|5Md ans|56Md ans|275Md ans'
    '14|28 ans|18M ans|300Md ans|3Bn ans|19Bn ans'
    '15|284 ans|477M ans|15Bn ans|218Bn ans|1Bd ans'
    '16|2k ans|12Md ans|812Bn ans|13Bd ans|94Bd ans'
    '17|28k ans|322Md ans|42Bd ans|840Bd ans|6Tn ans'
    '18|284k ans|8Bn ans|2Tn ans|52Tn ans|463Tn ans'
)

password_time_entry() {
    local length=$1 column=$2 row last=
    local -a fields
    for row in "${TIME_TABLE[@]}"; do
        IFS='|' read -r -a fields <<< "$row"
        if [ "${fields[0]}" = "$length" ]; then
            printf '%s' "${fields[$column]}"
            return
        fi
        if [ "${fields[0]}" = 18 ]; then
            last=${fields[$column]}
        fi
    done
    if [ "$length" -lt 4 ]; then
        printf '%s' 'Instantané'
    else
        printf '> %s' "$last"
    fi
}

format_time() {
    local entry=$1 prefix=
    if [[ "$entry" == '> '* ]]; then
        prefix='> '
        entry=${entry#'> '}
    fi
    if [ "$entry" = 'Instantané' ]; then
        printf '%s%s' "$prefix" "$(t time_instant)"
        return
    fi
    if [[ "$entry" =~ ^([0-9]+)(Md|Bn|Bd|Tn|k|M)[[:space:]]ans$ ]]; then
        local mantissa=${BASH_REMATCH[1]} suffix=${BASH_REMATCH[2]} exponent
        case "$suffix" in
            k) exponent='³' ;;
            M) exponent='⁶' ;;
            Md) exponent='⁹' ;;
            Bn) exponent='¹²' ;;
            Bd) exponent='¹⁵' ;;
            Tn) exponent='¹⁸' ;;
        esac
        printf '%s%s × 10%s %s' "$prefix" "$mantissa" "$exponent" "$(t time_years)"
        return
    fi
    local number unit key
    read -r number unit <<< "$entry"
    case "$unit" in
        minutes) key=time_minutes ;;
        heures) key=time_hours ;;
        jours) key=time_days ;;
        jour) key=time_day ;;
        mois) key=time_months ;;
        semaines) key=time_weeks ;;
        semaine) key=time_week ;;
        ans) key=time_years ;;
        an) key=time_year ;;
        *) printf '%s%s' "$prefix" "$entry"; return ;;
    esac
    printf '%s%s %s' "$prefix" "$number" "$(t "$key")"
}

time_category() {
    local entry=$1
    entry=${entry#'> '}
    if [ "$entry" = 'Instantané' ]; then
        printf '%s' cat_instant
        return
    fi
    if [[ "$entry" =~ ^([0-9]+)(Md|Bn|Bd|Tn|k|M)[[:space:]]ans$ ]]; then
        local mantissa=${BASH_REMATCH[1]} suffix=${BASH_REMATCH[2]}
        if [ "$suffix" = 'Bn' ] || [ "$suffix" = 'Bd' ] || [ "$suffix" = 'Tn' ]; then
            printf '%s' cat_green
        elif [ "$suffix" = 'Md' ] && [ "$mantissa" -ge 5 ]; then
            printf '%s' cat_green
        else
            printf '%s' cat_orange
        fi
        return
    fi
    local number unit
    read -r number unit <<< "$entry"
    if [ "$unit" = 'an' ]; then
        printf '%s' cat_red
    elif [ "$unit" = 'ans' ]; then
        printf '%s' cat_orange
    else
        printf '%s' cat_red
    fi
}

color_for_category() {
    case "$1" in
        cat_instant) printf '%b' "$PURPLE" ;;
        cat_red) printf '%b' "$RED" ;;
        cat_orange) printf '%b' "$ORANGE" ;;
        cat_green) printf '%b' "$GREEN" ;;
    esac
}

scale_marker() {
    if [ "$1" = "$2" ]; then
        printf '▶'
    else
        printf '■'
    fi
}

print_scale() {
    local category=$1
    printf '%b\n' "${BOLD}$(t scale_label)${RESET}"
    printf '%b %s %s  ' "$PURPLE" "$(scale_marker "$category" cat_instant)" "$(t scale_instant)"
    printf '%b %s %s  ' "$RED" "$(scale_marker "$category" cat_red)" "$(t scale_red)"
    printf '%b %s %s  ' "$ORANGE" "$(scale_marker "$category" cat_orange)" "$(t scale_orange)"
    printf '%b %s %s\n' "$GREEN" "$(scale_marker "$category" cat_green)" "$(t scale_green)"
}

generate_password() {
    local candidate chunk required=3
    if [[ "$special" == *[!A-Za-z0-9]* ]]; then
        required=4
    fi
    while :; do
        candidate=
        while [ "${#candidate}" -lt "$length" ]; do
            chunk=$(head -c 4096 /dev/urandom | tr -dc "$tr_charset")
            candidate="${candidate}${chunk}"
        done
        candidate=${candidate:0:$length}
        if [ "$length" -ge "$required" ]; then
            if [[ "$candidate" != *[a-z]* || "$candidate" != *[A-Z]* || "$candidate" != *[0-9]* ]]; then
                continue
            fi
            if [ "$required" -eq 4 ] && [[ "$candidate" != *[!A-Za-z0-9]* ]]; then
                continue
            fi
        fi
        printf '%s' "$candidate"
        return
    done
}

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

    password=$(generate_password)
    if [[ "$special" == *[!A-Za-z0-9]* ]]; then
        time_column=5
    else
        time_column=4
    fi
    time_entry=$(password_time_entry "$length" "$time_column")
    crack_time=$(format_time "$time_entry")
    strength_category=$(time_category "$time_entry")
    crack_color=$(color_for_category "$strength_category")

    trap '' INT
    printf '\n'
    printf '%b\n' "${CYAN}==========================================${RESET}"
    printf '%b\n' "${GREEN}${BOLD}         $(t generated)${RESET}"
    printf '%b\n' "${CYAN}==========================================${RESET}"
    printf '\n'
    printf '%b  %s%b\n' "$BOLD" "$password" "$RESET"
    printf '\n'
    printf '%b\n' "${CYAN}==========================================${RESET}"
    printf '%b\n' "${BOLD}${crack_color}$(t strength_label "$crack_time")${RESET}"
    printf '%b\n' "$(t strength_source)"
    print_scale "$strength_category"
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
