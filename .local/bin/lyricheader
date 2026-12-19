#!/usr/bin/env bash
set -euo pipefail

folder="${1:-.}"

get_tag() {
    local tag="$1"
    local file="$2"

    ffprobe -v error \
        -show_entries format_tags="$tag" \
        -show_entries stream_tags="$tag" \
        -of default=nw=1:nk=1 \
        "$file" 2>/dev/null |
        head -n 1
}

find "$folder" -type f -name '*.lrc' -print0 |
while IFS= read -r -d '' lrc; do

    base="${lrc%.lrc}"
    audio=""

    for ext in flac wav m4a mp3 opus ogg; do
        if [[ -f "$base.$ext" ]]; then
            audio="$base.$ext"
            break
        fi
    done

    [[ -z "$audio" ]] && continue

    artist=$(get_tag artist "$audio")
    album=$(get_tag album "$audio")
    title=$(get_tag title "$audio")

    if grep -qE '^\[(ar|al|ti):' "$lrc"; then
        echo "Skip: $(basename "$lrc")"
        continue
    fi

    # Gunakan metadata kalau ARTIST dan TITLE tersedia.
    # ALBUM boleh kosong.
    if [[ -n "$artist" && -n "$title" ]]; then
        header_artist="$artist"
        header_album="$album"
        header_title="$title"
    else
        # Kalau metadata ARTIST/TITLE tidak lengkap,
        # gunakan nama file sebagai title.
        filename=$(basename "$audio")
        filename="${filename%.*}"

        header_artist=""
        header_album=""
        header_title="$filename"
    fi

    tmp=$(mktemp)

    {
        [[ -n "$header_artist" ]] && printf '[ar:%s]\n' "$header_artist"
        [[ -n "$header_album" ]] && printf '[al:%s]\n' "$header_album"
        [[ -n "$header_title" ]] && printf '[ti:%s]\n' "$header_title"
        printf '\n'
        cat "$lrc"
    } > "$tmp"

    mv "$tmp" "$lrc"

    echo "Updated: $(basename "$lrc")"

done
