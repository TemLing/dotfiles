#!/usr/bin/env bash
set -euo pipefail

print_help() {
    cat <<'EOF'
Usage: fetchlyric.sh [<file|folder>] [-o|--output <folder>]

Unduh lirik tersinkron (.lrc) untuk satu file audio atau semua audio di folder.

Arguments:
  <file|folder>       File audio tunggal, atau folder yang dipindai rekursif.
                      Default: direktori saat ini.

Options:
  -o, --output <dir>  Simpan .lrc ke <dir>. Struktur subfolder sumber ditiru.
                      Tanpa opsi ini, .lrc ditulis di samping file lagu.
  -h, --help          Tampilkan bantuan ini lalu keluar.

Format audio: flac, m4a, mp3, opus, wav, ogg
Lagu yang sudah punya .lrc akan dilewati, jadi script aman dijalankan berulang.

Exit status:
  0  semua lagu berhasil diunduh atau memang sudah ada
  1  argumen tidak valid, atau ada lagu yang gagal diunduh

Contoh:
  fetchlyric.sh ~/Music/Album
  fetchlyric.sh ~/Music -o ~/Lirik
  fetchlyric.sh ~/Music/Album/lagu.mp3 -o ~/Lirik
  fetchlyric.sh .
EOF
}

usage() {
    echo "Usage: fetchlyric.sh [<file|folder>] [-o|--output <folder>] [-h|--help]" >&2
    echo "Coba 'fetchlyric.sh --help' untuk keterangan lengkap." >&2
    exit 1
}

folder=""
output=""

while [[ $# -gt 0 ]]; do
    case "$1" in
    -o | --output)
        [[ $# -ge 2 ]] || usage
        output="$2"
        shift 2
        ;;
    -h | --help)
        print_help
        exit 0
        ;;
    -*)
        echo "Unknown option: $1" >&2
        usage
        ;;
    *)
        if [[ -z "$folder" ]]; then
            folder="$1"
        else
            echo "Too many arguments: $1" >&2
            usage
        fi
        shift
        ;;
    esac
done

target="${folder:-.}"

get_tag() {
    local tag="$1"
    local file="$2"

    # || true: metadata hilang atau file rusak tidak boleh menghentikan loop
    ffprobe -v error \
        -show_entries format_tags="$tag" \
        -show_entries stream_tags="$tag" \
        -of default=nw=1:nk=1 \
        "$file" 2>/dev/null |
        head -n 1 || true
}

downloaded=0
skipped=0
failed=0

# process <path-lagu> <path-relatif>
# Path relatif dipakai untuk menyusun tujuan saat -o dipakai.
process() {
    local song="$1"
    local rel="$2"
    local outfile query artist album title tmp

    if [[ -n "$output" ]]; then
        outfile="$output/${rel%.*}.lrc"
    else
        outfile="${song%.*}.lrc"
    fi

    if [[ -f "$outfile" ]]; then
        echo "Skip: $(basename "$song")"
        skipped=$((skipped + 1))
        return 0
    fi

    artist=$(get_tag artist "$song")
    album=$(get_tag album "$song")
    title=$(get_tag title "$song")

    if [[ -n "$artist" && -n "$title" ]]; then
        query="$artist - $title"
        echo "Metadata: $query"
    else
        query="$(basename "$song")"
        query="${query%.*}"
        echo "Filename: $query"
    fi

    # syncedlyrics tidak membuat direktori induk, jadi buat lebih dulu
    mkdir -p "$(dirname "$outfile")"

    if ! syncedlyrics \
        -p lrclib netease musixmatch genius \
        --synced-only \
        -o "$outfile" \
        -- "$query"; then
        echo "Failed: $(basename "$song")"
        rm -f "$outfile"
        failed=$((failed + 1))
        return 1
    fi

    # syncedlyrics kadang exit 0 tanpa menulis apa pun
    if [[ ! -s "$outfile" ]]; then
        echo "Failed (lirik kosong): $(basename "$song")"
        rm -f "$outfile"
        failed=$((failed + 1))
        return 1
    fi

    tmp=$(mktemp)

    {
        [[ -n "$artist" ]] && printf '[ar:%s]\n' "$artist"
        [[ -n "$album" ]] && printf '[al:%s]\n' "$album"
        [[ -n "$title" ]] && printf '[ti:%s]\n' "$title"
        printf '\n'
        cat "$outfile"
    } >"$tmp"

    mv "$tmp" "$outfile"

    downloaded=$((downloaded + 1))
    echo "Downloaded: $outfile"
    echo

    return 0
}

# --- mode single file ---
if [[ -f "$target" ]]; then
    case "${target,,}" in
    *.flac | *.m4a | *.mp3 | *.opus | *.wav | *.ogg) ;;
    *)
        echo "Unsupported audio file: $target" >&2
        echo "Format yang didukung: flac, m4a, mp3, opus, wav, ogg" >&2
        exit 1
        ;;
    esac

    process "$target" "$(basename "$target")" || exit 1
    exit 0
fi

if [[ ! -d "$target" ]]; then
    echo "Not a file or directory: $target" >&2
    exit 1
fi

folder="$target"

# find hanya mengikuti symlink direktori pada argumen bila diberi trailing slash
if [[ -L "${folder%/}" ]]; then
    folder="${folder%/}/"
fi

# %P = path relatif terhadap titik awal pencarian, jadi tidak perlu memotong prefix
while IFS= read -r -d '' rel; do
    # trailing slash pada "$folder" sengaja dipertahankan untuk find (dibutuhkan
    # agar symlink direktori diikuti); rapikan hanya saat menyusun nama file
    if [[ "$folder" == "/" ]]; then
        song="/$rel"
    else
        song="${folder%/}/$rel"
    fi

    process "$song" "$rel" || true
done < <(find "$folder" -type f \( \
    -iname '*.flac' \
    -o -iname '*.m4a' \
    -o -iname '*.mp3' \
    -o -iname '*.opus' \
    -o -iname '*.wav' \
    -o -iname '*.ogg' \
    \) -printf '%P\0')

if [[ $((downloaded + skipped + failed)) -eq 0 ]]; then
    echo "Tidak ada file audio ditemukan di: $folder"
    exit 0
fi

echo "Selesai: ${downloaded} diunduh, ${skipped} dilewati, ${failed} gagal."

[[ "$failed" -eq 0 ]]
