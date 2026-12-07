#!/usr/bin/env bash
set -euo pipefail

if [ -z "${1:-}" ]; then
    :
else
    RSS_URL=$1
    if [ -n "${2:-}" ]; then
        if [[ $2 == "-l" ]]; then
            if [ -n "${3:-}" ]; then
                if [[ $3 =~ ^[0-9]+$ ]]; then
                    LIMIT=$3
                else
                    echo "[Error] The -l option requires a numeric argument." >&2
                    exit 1
                fi
            else
                echo "[Error] The -l option requires a numeric argument." >&2
                exit 1
            fi
        elif [ -n "${3:-}" ]; then
            if [[ $3 == "-l" ]]; then
                if [ -n "${4:-}" ]; then
                    if [[ $4 =~ ^[0-9]+$ ]]; then
                        LIMIT=$4
                    else
                        echo "[Error] The -l option requires a numeric argument." >&2
                        exit 1
                    fi
                else
                    echo "[Error] The -l option requires a numeric argument." >&2
                    exit 1
                fi
            else
                LIMIT=5
            fi
        else
            LIMIT=5
        fi
    else
        LIMIT=5
    fi
fi

help_mode() {
    echo "Usage: rssyomiyasu <URL> [OPTION]"
    echo "RSS reader with readable format"
    printf "\t-h\t--help\t\tdisplay this help and exit\n"
    printf "\t-n\t\t\toutput without using gum\n"
    printf "\t-l <LIMIT>\t\tmaximum number of records to display(default:5)\n"
    echo "Examples:"
    printf "\trssyomiyasu https://example.com\n"
    printf "\trssyomiyasu https://example.com -n\n"
    printf "\trssyomiyasu --help\n"
}

render_card() {
    local TITLE=$1
    local DATE=$2
    local URL=$3
    local W_TITLE=$4
    local W_DATE=$5
    local W_URL=$6
    local COL_TITLE
    local COL_DATE
    local COL_URL
    
    COL_TITLE=$(gum style --bold --foreground "#CCC" --background "#00F" --border rounded --border-foreground "#CCC" --border-background "#000" --width "$W_TITLE" --padding "0 1" -- "$TITLE")
    COL_DATE=$(gum style --foreground "#CCC" --background "#00F" --border rounded --border-foreground "#CCC" --border-background "#000" --width "$W_DATE" --padding "0 1" -- "$DATE")
    COL_URL=$(gum style --foreground "#CCC" --background "#00F" --border rounded --border-foreground "#CCC" --border-background "#000" --width "$W_URL" --padding "0 1" -- "$URL")

    gum join --horizontal --align top "$COL_TITLE" "$COL_DATE" "$COL_URL"
}

fetch_rss() {
    curl -sSL -A "Mozilla/5.0" "$RSS_URL" | python3 -c '
import sys, xml.etree.ElementTree as ET
limit = int(sys.argv[1])
root = ET.fromstring(sys.stdin.read())
items = root.findall(".//item") or root.findall(".//{http://www.w3.org/2005/Atom}entry")
for item in items[:limit]:
    title_el = item.find("title")
    if title_el is None:
        title_el = item.find("{http://www.w3.org/2005/Atom}title")
    title = (title_el.text or "").replace("\n", " ").replace("\t", " ").strip()
    date_el = item.find("pubDate")
    if date_el is None:
        date_el = item.find("{http://www.w3.org/2005/Atom}updated")
    pub_date = (date_el.text or "").strip()
    if date_el is None:
        pub_date = "n.d."
    
    link_el = item.find("link")
    if link_el is None:
        link_el = item.find("{http://www.w3.org/2005/Atom}link")
    link = (link_el.text or link_el.attrib.get("href", "")).strip()
    if link_el is None:
        link = ""
    print(f"{title}\t{pub_date}\t{link}")
' "$LIMIT"
}

nogum_mode() {
    echo RSS reader with readable format
    echo "[Info ] rssyomiyasu is running with no-gum mode."
    echo Checking dependency...
    if command -v curl >/dev/null 2>&1; then
        if command -v python3 >/dev/null 2>&1; then
            echo Dependency check complete successfully.
        else
            echo "[Error] python3 is not installed. please insatall python3." >&2
            exit 1
        fi
    else
        echo "[Error] curl is not installed. please install curl." >&2
        exit 1
    fi

    echo "Collecting RSS data..."
    echo
    printf "%-20s %-32s %s\n" "Title" "Date" "Link"
    printf "%-20s %-32s %s\n" "----" "----" "----"
    fetch_rss | while IFS=$'\t' read -r TITLE DATE URL; do
        printf "%-20s %-32s %s\n" "$TITLE" "$DATE" "$URL"
    done
}

gum_mode() {
    echo RSS reader with readable format
    echo Checking dependency...
    if command -v gum >/dev/null 2>&1; then
        if command -v curl >/dev/null 2>&1; then
            if command -v python3 >/dev/null 2>&1; then
                echo Dependency check complete successfully.
            else
                echo "[Error] python3 is not installed. please insatall python3." >&2
                exit 1
            fi
        else
            echo "[Error] curl is not installed. please install curl." >&2
            exit 1
        fi
    else
        echo "[Warn ] gum is not installed. instead, we'll use nogum mode." >&2
        nogum_mode
        return
    fi

    local TERM_COLS=$(tput cols 2>/dev/null || echo 80)
    local CARD_WIDTH=$(( TERM_COLS > 120 ? 120 : TERM_COLS - 2 ))
    local INNER_WIDTH=$(( CARD_WIDTH - 4 ))
    local W_DATE=33
    local W_TITLE=$(( (INNER_WIDTH - W_DATE) * 55 / 100 ))
    local W_URL=$(( INNER_WIDTH - W_DATE - W_TITLE ))

    gum style \
        --foreground "#CCC" \
        --background "#00F" \
        --border rounded \
        --border-foreground "#CCC" \
        --border-background "#000" \
        --align center \
        --width "$CARD_WIDTH" \
        --margin "1 0" \
        --padding "0 1" \
        "RSS-Yomiyasu-CLI" \
        "$(gum style --foreground 245 "$RSS_URL")"

    local TIT_TITLE=$(gum style --bold --foreground "#CCC" --background "#00F" --border rounded --border-foreground "#CCC" --border-background "#000" --width "$W_TITLE" --padding "0 1" -- "Title")
    local TIT_DATE=$(gum style --bold --foreground "#CCC" --background "#00F" --border rounded --border-foreground "#CCC" --border-background "#000" --width "$W_DATE" --padding "0 1" -- "Date")
    local TIT_LINK=$(gum style --bold --foreground "#CCC" --background "#00F" --border rounded --border-foreground "#CCC" --border-background "#000" --width "$W_URL" --padding "0 1" -- "URL")

    gum join --horizontal --align top "$TIT_TITLE" "$TIT_DATE" "$TIT_LINK"

    fetch_rss $(( W_TITLE - 2 )) $(( W_DATE - 2 )) $(( W_URL - 2 )) | while IFS=$'\t' read -r TITLE DATE URL; do
        render_card "$TITLE" "$DATE" "$URL" "$W_TITLE" "$W_DATE" "$W_URL"
    done

}

if [ -z "${1:-}" ]; then
    help_mode
elif [[ $1 == "--help" || $1 == "-h" ]]; then
    help_mode
elif [[ ${2:-} == "--help" || ${2:-} == "-h" ]]; then
    help_mode
elif [[ ${2:-} == "-n" ]]; then
    nogum_mode
elif [[ ${2:-} == "-l" && ${4:-} == "-n" ]]; then
    nogum_mode
elif [ -z "${2:-}" ] || [[ ${2:-} == "-l" ]]; then
    gum_mode
else
    echo "[Error] something went wrong. please retry" >&2
fi