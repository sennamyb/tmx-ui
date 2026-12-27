# ==========================================================
#  tmx-ui // Interactive Slash-Command Palette (/)
# ==========================================================

typeset -ga _TMX_PALETTE_ITEMS=(
    "gbuild|run gradlew from any subfolder"
    "ndk-env|export local android ndk & clang"
    "apk-info |inspect apk package & sdk"
    "proj-init |scaffold cpp, py, node, sh"
    "cmake-build|compile cmake with all cores"
    "gitpush \"\"|stage, commit & push"
    "gitundo|soft-reset last commit"
    "git-sync|fetch & rebase branch"
    "git-clean-branches|prune merged local branches"
    "env-check|audit installed dev tools"
    "bench-cmd \"\"|measure command time (ms)"
    "json-fmt |format & validate json"
    "ssh-gen|create ed25519 key & copy"
    "logcat-app |filter adb logcat by pid"
    "serve|start local http server"
    "killport |free occupied local port"
    "extract |unpack zip, tar.xz, 7z, rar"
    "verify |check sha256 hash"
)

_tmx_slash_palette() {
    if [[ -n "$BUFFER" ]]; then
        zle self-insert
        return
    fi

    local total=${#_TMX_PALETTE_ITEMS[@]}
    local selected=1
    local win_size=6
    local offset=0
    local cols=${COLUMNS:-44}
    local desc_w=$(( cols - 25 ))
    (( desc_w < 10 )) && desc_w=10
    local key seq

    printf "\033[?25l"

    while true; do
        if (( selected <= offset )); then
            offset=$(( selected - 1 ))
        elif (( selected > offset + win_size )); then
            offset=$(( selected - win_size ))
        fi

        printf "\n\r\033[2K\033[1;31m┌─ TMX-UI PALETTE \033[0;90m(↑/↓ • Enter • Esc)\033[0m"

        local i=1
        while (( i <= win_size )); do
            local idx=$(( offset + i ))
            printf "\n\r\033[2K"
            if (( idx <= total )); then
                local item="${_TMX_PALETTE_ITEMS[$idx]}"
                local cmd="${item%%|*}"
                local desc="${item#*|}"
                if (( idx == selected )); then
                    printf "\033[1;31m│\033[0m\033[41;1;37m ▸ %-18s\033[0m \033[1;37m%-${desc_w}s\033[0m" "$cmd" "${desc:0:$desc_w}"
                else
                    printf "\033[1;31m│\033[0m  \033[1;37m%-18s\033[0m \033[0;90m%-${desc_w}s\033[0m" "$cmd" "${desc:0:$desc_w}"
                fi
            fi
            (( i++ ))
        done

        printf "\n\r\033[2K\033[1;31m└─ [%d/%d] ──────────────────────────\033[0m" "$selected" "$total"
        printf "\033[%dA\r\033[2K\033[1;31m❯\033[0m \033[1;37m/%s\033[0m" "$(( win_size + 2 ))" "${_TMX_PALETTE_ITEMS[$selected]%%|*}"

        IFS= read -rs -k 1 key
        if [[ "$key" == $'\e' ]]; then
            read -rs -k 2 -t 0.05 seq || seq=""
            case "$seq" in
                "[A") (( selected > 1 )) && (( selected-- )) || selected=$total ;;
                "[B") (( selected < total )) && (( selected++ )) || selected=1 ;;
                "")   BUFFER=""; break ;;
            esac
        elif [[ "$key" == $'\n' || "$key" == $'\r' ]]; then
            BUFFER="${_TMX_PALETTE_ITEMS[$selected]%%|*}"
            CURSOR=${#BUFFER}
            [[ "$BUFFER" == *'""' ]] && (( CURSOR-- ))
            break
        elif [[ "$key" == "q" || "$key" == "Q" ]]; then
            BUFFER=""
            break
        fi
    done

    printf "\n\r\033[J\033[1A\033[?25h"
    zle reset-prompt
}

zle -N _tmx_slash_palette
bindkey '/' _tmx_slash_palette
