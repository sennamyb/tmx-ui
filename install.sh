#!/data/data/com.termux/files/usr/bin/bash

# ==========================================================
#  tmx-ui - Precision Workstation Overhaul for Termux
#  Author : sennamyb (https://github.com/sennamyb)
# ==========================================================

set -e

GH_BASE="https://github.com"
SUB="raw"
DOM="githubusercontent.com"
REPO_RAW="https://${SUB}.${DOM}/sennamyb/tmx-ui/main"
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
        curl -fsSL "$REPO_RAW/$rel_path" -o "$dest_path"
    fi
}

check_env() {
    if [[ ! -d "/data/data/com.termux" ]]; then
        err "this script must be run inside termux."
    fi
}

backup_existing() {
    if [[ ! -d "$BACKUP_DIR" ]]; then
        info "backing up existing configs to ${DIM}$BACKUP_DIR${NC}..."
        mkdir -p "$BACKUP_DIR"
        [[ -d "$TERMUX_DIR" ]] && cp -r "$TERMUX_DIR" "$BACKUP_DIR/termux_dir" 2>/dev/null || true
        [[ -f "$ZSHRC" ]] && cp "$ZSHRC" "$BACKUP_DIR/zshrc" 2>/dev/null || true
        [[ -f "$HOME/.bashrc" ]] && cp "$HOME/.bashrc" "$BACKUP_DIR/bashrc" 2>/dev/null || true
        success "backup saved."
    else
        info "existing backup found, skipping overwrite."
    fi
}

restore_backup() {
    banner
    if [[ ! -d "$BACKUP_DIR" ]]; then
        err "no backup found at $BACKUP_DIR."
    fi

    info "restoring original termux configuration..."
    rm -rf "$TERMUX_DIR" "$HOME/.config/fastfetch" "$HOME/.config/starship.toml" "$CONFIG_DIR" "$HOME/.hushlogin"
    [[ -d "$BACKUP_DIR/termux_dir" ]] && cp -r "$BACKUP_DIR/termux_dir" "$TERMUX_DIR"
    [[ -f "$BACKUP_DIR/zshrc" ]] && cp "$BACKUP_DIR/zshrc" "$ZSHRC" || rm -f "$ZSHRC"
    [[ -f "$BACKUP_DIR/bashrc" ]] && cp "$BACKUP_DIR/bashrc" "$HOME/.bashrc"

    chsh -s bash
    termux-reload-settings
    success "restored! restart termux to finish."
    exit 0
}

install_packages() {
    info "updating packages & installing core tools..."
    pkg update -y -o Dpkg::Options::="--force-confold" >/dev/null 2>&1
    pkg install -y zsh git curl fastfetch starship >/dev/null 2>&1

    info "installing zsh autosuggestions & syntax highlighting..."
    mkdir -p "$PLUGIN_DIR"
    [[ ! -d "$PLUGIN_DIR/zsh-autosuggestions" ]] && \
        git clone --depth=1 "${GH_BASE}/zsh-users/zsh-autosuggestions.git" "$PLUGIN_DIR/zsh-autosuggestions" >/dev/null 2>&1
    [[ ! -d "$PLUGIN_DIR/zsh-syntax-highlighting" ]] && \
        git clone --depth=1 "${GH_BASE}/zsh-users/zsh-syntax-highlighting.git" "$PLUGIN_DIR/zsh-syntax-highlighting" >/dev/null 2>&1

    success "dependencies & plugins ready."
}

apply_ui() {
    local theme=$1

    info "applying color profile (${W}$theme${NC}) & extra-keys..."
    fetch_file "themes/${theme}.properties" "$TERMUX_DIR/colors.properties"
    fetch_file "config/termux.properties" "$TERMUX_DIR/termux.properties"

    info "installing JetBrainsMono Nerd Font..."
    pkg install -y ttf-jetbrains-mono-nerd >/dev/null 2>&1 || true
    local sys_font=$(find /data/data/com.termux/files/usr/share/fonts -iname "*JetBrainsMono*Regular*.ttf" 2>/dev/null | head -n 1)
    [[ -n "$sys_font" ]] && cp "$sys_font" "$TERMUX_DIR/font.ttf"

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
