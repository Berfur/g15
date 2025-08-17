#!/bin/bash
# g15message-italian.sh
# Wrapper per g15message che converte lettere accentate italiane
# e passa tutte le opzioni originali.

# Controllo se g15message è disponibile
if ! command -v g15message >/dev/null 2>&1; then
    echo "Errore: g15message non trovato o non eseguibile. Installalo e assicurati che sia nel PATH." >&2
    exit 1
fi

# Funzione di conversione accenti -> ASCII
sanitize() {
    echo "$1" | sed \
        -e "s/à/a'/g" -e "s/À/A'/g" \
        -e "s/è/e'/g" -e "s/È/E'/g" \
        -e "s/é/e'/g" -e "s/É/E'/g" \
        -e "s/ì/i'/g" -e "s/Ì/I'/g" \
        -e "s/ò/o'/g" -e "s/Ò/O'/g" \
        -e "s/ù/u'/g" -e "s/Ù/U'/g"
}

opts=()
msg=""

 Parsing degli argomenti
while [[ $# -gt 0 ]]; do
    case "$1" in
        -t)  # titolo -> da sanificare
            shift
            title=""
            # raccoglie tutto fino alla prossima opzione
            while [[ $# -gt 0 && ! "$1" =~ ^- ]]; do
                if [[ -z "$title" ]]; then
                    title="$1"
                else
                    title="$title $1"
                fi
                shift
            done
            opts+=("-t" "$(sanitize "$title")")
            ;;
        -o|-d|-f)  # opzioni con argomento non testuale
            opts+=("$1" "$2")
            shift 2
            ;;
        -y)  # opzione senza argomento
            opts+=("$1")
            shift
            ;;
        -*)  # altre opzioni sconosciute senza argomento
            opts+=("$1")
            shift
            ;;
        *)   # tutto il resto è messaggio principale
            msg_parts+=("$1")
            shift
            ;;
    esac
done

# Sanifica il messaggio principale
msg=$(sanitize "${msg_parts[*]}")

# Invoca g15message
g15message "${opts[@]}" "$msg"

