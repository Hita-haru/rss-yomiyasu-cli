#!/usr/bin/env bash
set -euo pipefail

nogum_mode() {
    echo a
}

gum_mode() {
    echo RSS reader with readable format
    echo "[Info ] rssyomiyasu is running with no-gum mode."
}

help_mode() {
    echo "Usage: rssyomiyasu [URL] [OPTION]"
    echo "RSS reader with readable format"
    printf "\t-h\t--help\t\tdisplay this help and exit\n"
    printf "\t-n\t\t\toutput without using gum\n"
    echo "Examples:"
    printf "\trssyomiyasu https://example.com"
    printf "\trssyomiyasu https://example.com -n"
    printf "\trssyomiyasu --help"
}

if [ -z "${1:-}" ]; then
    help_mode
elif [[ $1 == "--help" ]]; then
    help_mode
elif [[ $1 == "-h" ]]; then
    help_mode
elif [ -z "${2:-}" ]; then
    echo "Error: URL is missing" >&2
    exit 1
elif [[ $2 == "-n" ]]; then
    RSS_URL=$1
    nogum_mode
elif [[ $2 == "--help" ]]; then
    help_mode
elif [[ $2 == "-h" ]]; then
    help_mode
else
    RSS_URL=$1
    gum_mode
fi
