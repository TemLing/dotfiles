#!/usr/bin/env bash
# catatan.sh — Pengelola catatan Obsidian dengan Rofi dan Neovim

set -euo pipefail

VAULT_DIR="$HOME/Obsidian/My Vault ku/+"
TERM="kitty"
EDITOR="nvim"

# Pastikan direktori vault tersedia
if [[ ! -d "$VAULT_DIR" ]]; then
    notify-send "Catatan" "Direktori vault tidak ditemukan: $VAULT_DIR"
    exit 1
fi

# Pilih aksi melalui Rofi
PILIHAN=$(printf '%s\n' \
    "Buat catatan baru" \
    "Buka catatan yang ada" |
    rofi -dmenu -i -p "Catatan" -theme ~/.config/rofi/themes/modern-config-edit.rasi) || exit 0

case "$PILIHAN" in
    "Buat catatan baru")
        # Input nama catatan
        NAMA=$(rofi -dmenu -p "Nama catatan" -theme ~/.config/rofi/themes/modern-config-edit.rasi) || exit 0

        # Abaikan input kosong
        [[ -z "$NAMA" ]] && exit 0

        # Tambahkan ekstensi .md jika belum ada
        [[ "$NAMA" == *.md ]] || NAMA="${NAMA}.md"

        # Tolak path traversal dan nama berupa path
        if [[ "$NAMA" == */* || "$NAMA" == "."* || "$NAMA" == *".."* ]]; then
            notify-send "Catatan" "Nama file tidak valid."
            exit 1
        fi

        FILE="$VAULT_DIR/$NAMA"

        # Jangan menimpa catatan yang sudah ada
        if [[ -e "$FILE" ]]; then
            notify-send "Catatan" "File sudah ada: $NAMA"
            exit 1
        fi

        cd "$VAULT_DIR"
        # Buat file baru dan buka di Neovim
        touch "$FILE"
        exec "$TERM" -e "$EDITOR" "$FILE"
        ;;

    "Buka catatan yang ada")
        # Tampilkan seluruh catatan Markdown dalam vault
        cd "$VAULT_DIR"

        mapfile -t NOTES < <(
            find "$VAULT_DIR" -type f -name '*.md' -printf '%P\n' |
                sort
        )

        [[ ${#NOTES[@]} -eq 0 ]] && {
            notify-send "Catatan" "Belum ada catatan Markdown."
            exit 0
        }

        SELECTED=$(printf '%s\n' "${NOTES[@]}" |
            rofi -dmenu -i -p "Pilih catatan")  || exit 0

        [[ -z "$SELECTED" ]] && exit 0

        # Buka catatan yang dipilih
        exec "$TERM" -e "$EDITOR" "$VAULT_DIR/$SELECTED"
        ;;

    *)
        exit 0
        ;;
esac
