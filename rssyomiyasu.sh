#!/usr/bin/env bash
set -euo pipefail

if [ -z "${1:-}" ]; then
    :
else
    RSS_URL=$1
    if [ -n "${2:-}" ]; then
        if [[ $2 == "-l" ]]; then
            if [ -n "${3:-} "]; then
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
                :
            fi
        else
            :
        fi
    else
        :
    fi
fi

LIMIT=${3:-5}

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
    fetch_rss | while IFS=$'\t' read -r TITLE DATE LINK; do
        printf "%-20s %-32s %s\n" "$TITLE" "$DATE" "$LINK"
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
        echo "[Error] gum is not installed. please install gum or run this tool with the -n option." >&2
        exit 1
    fi
}

help_mode() {
    echo "Usage: rssyomiyasu <URL> [OPTION]"
    echo "RSS reader with readable format"
    printf "\t-h\t--help\t\tdisplay this help and exit\n"
    printf "\t-n\t\t\toutput without using gum\n"
    printf "\t-l <LIMIT>\t\t\tmaximum number of records to display(default:5)\n"
    echo "Examples:"
    printf "\trssyomiyasu https://example.com\n"
    printf "\trssyomiyasu https://example.com -n\n"
    printf "\trssyomiyasu --help\n"
}

if [ -z "${1:-}" ]; then
    help_mode
elif [[ $1 == "--help" ]]; then
    help_mode
elif [[ $1 == "-h" ]]; then
    help_mode
elif [ -z "${2:-}" ]; then
    gum_mode
elif [[ $2 == "-n" ]]; then
    nogum_mode
elif [[ $2 == "--help" ]]; then
    help_mode
elif [[ $2 == "-h" ]]; then
    help_mode
else
    echo "[Error] something went wrong. please retry" >&2
fi