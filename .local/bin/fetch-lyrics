#!/usr/bin/env bash
set -euo pipefail

folder="${1:-.}"

find "$folder" -type f \( \
    -iname '*.flac' \
    -o -iname '*.m4a' \
    -o -iname '*.mp3' \
    -o -iname '*.opus' \
    -o -iname '*.wav' \
\) -print0 |
while IFS= read -r -d '' song; do

    outfile="${song%.*}.lrc"

    if [[ -f "$outfile" ]]; then
        echo "Skip: $(basename "$song")"
        continue
    fi

    artist=$(ffprobe -v error \
        -show_entries format_tags=artist \
        -of default=nw=1:nk=1 "$song" 2>/dev/null || true)

    title=$(ffprobe -v error \
        -show_entries format_tags=title \
        -of default=nw=1:nk=1 "$song" 2>/dev/null || true)

    # Kalau metadata ARTIST + TITLE lengkap, gunakan metadata
    if [[ -n "$artist" && -n "$title" ]]; then
        query="$artist - $title"
        echo "Metadata: $query"
    else
        # Kalau metadata tidak lengkap, gunakan nama file
        query="$(basename "$song")"
        query="${query%.*}"
        echo "Filename: $query"
    fi

    syncedlyrics \
        -p lrclib netease musixmatch genius \
        --synced-only \
        -o "$outfile" \
        -- "$query"

done
