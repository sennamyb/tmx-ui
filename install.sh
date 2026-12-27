#!/data/data/com.termux/files/usr/bin/bash

# ==========================================================
#  tmx-ui - Precision Workstation Overhaul for Termux
#  Author : sennamyb (https://github.com/sennamyb)
# ==========================================================

set -e

GH_BASE="https://github.com"
RAW_BASE="https://raw.githubusercontent.com"
REPO_RAW="${RAW_BASE}/sennamyb/tmx-ui/main"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TERMUX_DIR="$HOME/.termux"
BACKUP_DIR="$HOME/.tmx-ui_backup"
CONFIG_DIR="$HOME/.config/tmx-ui"
PLUGIN_DIR="$CONFIG_DIR/plugins"
ZSHRC="$HOME/.zshrc"

R='\033[0;31m'
G='\033[0;32m'
Y='\033[1;33m'
W='\033[1;37m'
DIM='\033[0;90m'
NC='\033[0m'

banner() {
    clear
    echo -e "${R}┌──────────────────────────────────────────────────┐${NC}"
    echo -e "${R}│${NC} ${W}TMX-UI${NC} ${DIM}// PRECISION WORKSTATION OVERHAUL${NC}         ${R}│${NC}"
    echo -e "${R}└──────────────────────────────────────────────────┘${NC}\n"
}

info()    { echo -e "${R}[*]${NC} $1"; }
success() { echo -e "${G}[+]${NC} $1"; }
err()     { echo -e "${R}[-]${NC} $1"; exit 1; }

fetch_file() {
    local rel_path=$1
    local dest_path=$2
    mkdir -p "$(dirname "$dest_path")"
    if [[ -f "$SCRIPT_DIR/$rel_path" ]]; then
        cp "$SCRIPT_DIR/$rel_path" "$dest_path"
    else
        fetch_file "assets/font.ttf" "$TERMUX_DIR/font.ttf"

    info "applying telemetry header, prompt & developer toolkit..."
    fetch_file "config/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
    fetch_file "config/starship.toml" "$HOME/.config/starship.toml"
    fetch_file "shell/tools.zsh" "$CONFIG_DIR/tools.zsh"
    fetch_file "shell/palette.zsh" "$CONFIG_DIR/palette.zsh"
    fetch_file "shell/zshrc" "$ZSHRC"

    touch "$HOME/.hushlogin"
    chsh -s zsh
    termux-reload-settings
    success "workstation environment applied."
}

main() {
    check_env
    banner

    echo -e "${W}Select workstation color profile:${NC}"
    echo -e "  ${R}[1]${NC} Obsidian Pro        ${DIM}(amoled matte black + crimson accent)${NC}"
    echo -e "  ${R}[2]${NC} Vesper Carbon       ${DIM}(deep charcoal + warm amber & mint)${NC}"
    echo -e "  ${Y}[3]${NC} Restore Default     ${DIM}(revert to original backup)${NC}"
    echo -e "  ${DIM}[0]${NC} Exit\n"

    exec </dev/tty
    read -rp "Enter choice [0-3]: " choice

    case $choice in
        1) THEME="obsidian" ;;
        2) THEME="vesper" ;;
        3) restore_backup ;;
        0) echo "exited."; exit 0 ;;
        *) err "invalid option." ;;
    esac

    echo ""
    backup_existing
    install_packages
    apply_ui "$THEME"

    echo -e "\n${G}┌──────────────────────────────────────────────────┐${NC}"
    echo -e "${G}│  tmx-ui workstation installed successfully!      │${NC}"
    echo -e "${G}│  type '/' for command palette or 'tmx-help'.     │${NC}"
    echo -e "${G}└──────────────────────────────────────────────────┘${NC}\n"
}

main "$@"
