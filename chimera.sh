#!/usr/bin/env bash
#
# CHIMERA - Personal Arch Linux pentesting workstation setup
#   - Wayland / Hyprland (configured with the HyDE theme from HyDE-Project/HyDE)
#   - Firefox + Chrome, BurpSuite, hydra, John the Ripper, SecLists
#   - Python / Go / Rust, Alacritty, tmux, Neovim, fzf, Yazi + Dolphin
#   - zsh + autosuggestions + syntax-highlighting + starship
#   - opencode, Flameshot, app launcher (HyDE's themed rofi menu)
#   - fastfetch with the Chimera ASCII logo
#
# Run as your normal user (NEVER as root). The script uses sudo internally.

set -euo pipefail

# ---------------------------------------------------------------------------
# Guards
# ---------------------------------------------------------------------------
if [[ ${EUID} -eq 0 ]]; then
    echo "ERROR: do not run this script as root. Run it as your regular user;" >&2
    echo "       it will ask for sudo only where needed." >&2
    exit 1
fi

if [[ ! -f /etc/arch-release ]]; then
    echo "ERROR: this script targets Arch Linux only." >&2
    exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
    echo "ERROR: sudo is required." >&2
    exit 1
fi

info()  { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
fail()  { printf '\n\033[1;31mERROR:\033[0m %s\n' "$*" >&2; exit 1; }

# Retry a command a few times; used for network-bound pacman/yay downloads.
retry() {
    local attempts="$1"; shift
    local attempt
    for (( attempt=1; attempt<=attempts; attempt++ )); do
        if "$@"; then
            return 0
        fi
        if (( attempt < attempts )); then
            info "Command failed (attempt ${attempt}/${attempts}); retrying in 10s..."
            sleep 10
        fi
    done
    return 1
}

print_banner() {
    printf '\033[1;36m'
    cat <<'TITLE'
 ██████╗██╗  ██╗██╗███╗   ███╗███████╗██████╗  █████╗
██╔════╝██║  ██║██║████╗ ████║██╔════╝██╔══██╗██╔══██╗
██║     ███████║██║██╔████╔██║█████╗  ██████╔╝███████║
██║     ██╔══██║██║██║╚██╔╝██║██╔══╝  ██╔══██╗██╔══██║
╚██████╗██║  ██║██║██║ ╚═╝ ██║███████╗██║  ██║██║  ██║
 ╚═════╝╚═╝  ╚═╝╚═╝╚═╝     ╚═╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝
TITLE
    printf '\033[0m\033[1;33m'
    cat <<'ART'
          ⠀⠀⣠⣶⣿⢿⣶⣦⡀
          ⢀⣾⡿⠁⠀⠀⠈⢻⣷
          ⢸⣿⠁⠀⠀⠀⠀⣸⡿⠀⠀⠀⠀⠀⠐⠋⠉⠙⠻⢷⣦⡀⠘⣦
          ⢿⣿⠀⠀⠀⠀⣾⠋⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠻⣿⣄⢸⣧
          ⢸⣿⣧⠀⠀⠀⠻⣄⣀⣀⣀⡀⠀⠀⠀⠀⠀⠘⢶⣶⣤⣿⣿⣾⣿⡄
          ⠀⢻⣿⣧⡀⠀⠀⠈⠉⠛⠛⠛⠳⠄⠀⠀⠀⠀⢠⣿⣿⣿⣿⣿⣽⣿⣄
          ⠀⠀⠹⣿⣿⣦⣀⠀⠀⠀⠀⣀⣀⣀⠀⠀⠀⠀⣿⣿⣿⣿⣿⠿⣿⣿⣿⡇
          ⠀⠀⠀⠈⠻⣿⣿⣷⣄⣰⣿⠟⠛⠻⣿⣆⠀⠸⣿⣿⣿⣿⡇⠀⠺⠏⠁
          ⠀⠀⠀⠀⠀⠈⠻⣿⣿⣿⠁⠀⠀⠀⠸⣿⡇⢸⣿⣿⣿⠿⣛⣀⣤⣤⣀⡀
          ⠀⠀⠀⠀⠀⠀⠀⢻⣿⣿⡀⠀⠀⠀⢀⣿⡇⢸⣿⡿⣨⣿⣿⢟⣿⣿⣿⣿⣦⣄
          ⠀⠀⠀⠀⠀⠀⠀⣸⣿⣿⠁⠀⠀⢀⣾⣿⣧⡼⣫⢾⣿⣿⣿⣾⣿⣿⣿⣿⣿⣿⣿⣿⣶
          ⠀⠀⠀⠀⠀⣀⣼⣿⣿⡟⣀⣠⣴⣿⣿⣿⣿⣿⣷⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⠛⢿⠟
          ⠀⠀⢀⣴⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣀⡄
          ⠀⣰⣿⡿⠋⣡⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡏⠉⢿⡿⠃
          ⢠⣿⡟⠀⢀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
          ⠈⣿⣷⣤⣼⣿⣿⣿⣿⡟⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠃⠉
          ⠀⠈⢛⣿⣿⣿⣿⡿⠟⠈⠻⣿⣿⣿⡇⠉⣹⣿⣿⣿⣿⠿⢿⣫⣾⣿⣷⡄
          ⠀⢠⣿⣿⠟⠉⠁⠀⠀⠀⣰⣿⣿⠟⠁⠀⠘⢿⣿⣿⣿⠀⠈⠻⢿⣿⣿⣿⡄
          ⠀⣼⣿⡏⠀⠀⠀⠀⠀⠀⠙⢿⣿⣄⠀⠀⠀⠀⢻⣿⣿⣇⠀⠀⠀⠙⠻⣿⣿⣦
          ⠀⣿⣿⣿⣶⡄⠀⠀⠀⠀⠀⠈⠻⢿⣿⡿⠆⠀⠀⢿⣿⣿⣦⣤⡀⠀⠀⠙⠻⣿⣿⣿⣷⡄
          ⠀⠈⠉⠉⠁⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠻⠿⠿⠿⠟⠀⠀⠀⠀⠀⠉⠉
ART
    printf '\033[0m\033[2m  Arch Linux pentest workstation — Hyprland + HyDE\033[0m\n\n'
}
print_banner

# Keep the sudo timestamp fresh during the long HyDE dependency install.
sudo -v
( while true; do sudo -n true; sleep 60; kill -0 "$$" 2>/dev/null || exit; done ) 2>/dev/null &
SUDO_KEEPALIVE_PID=$!
trap 'kill "${SUDO_KEEPALIVE_PID}" 2>/dev/null || true' EXIT

# ---------------------------------------------------------------------------
# 1. Full system update (Arch does not support partial upgrades)
# ---------------------------------------------------------------------------
info "Updating the system"
retry 3 sudo pacman -Syu --noconfirm --disable-download-timeout || \
    fail "System update failed. Check your network/mirrors and re-run."

# ---------------------------------------------------------------------------
# 2. Official repository packages
# ---------------------------------------------------------------------------
PACKAGES=(
    # Build / network basics
    base-devel git curl wget unzip jq

    # Hyprland base (HyDE installs its own deps on top of this)
    hyprland xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    hyprpolkitagent networkmanager

    # Browsers
    firefox librewolf

    # Pentesting
    hydra john nmap gobuster nikto sqlmap hashcat impacket
    wireshark-qt tcpdump bettercap metasploit zaproxy

    # Languages / dev
    python python-pip go rust gopls rust-analyzer nodejs npm
    uv python-pipx

    # Terminal / editor / shell
    alacritty tmux neovim fzf
    zsh zsh-autosuggestions zsh-syntax-highlighting zsh-completions starship
    ripgrep fd lsof

    # File managers: Yazi (terminal) + Dolphin (GUI, themed by HyDE)
    yazi chafa ffmpegthumbnailer poppler dolphin

    # CLI productivity
    zoxide bat eza lazygit tealdeer zellij fastfetch

    # Screenshots / clipboard / Wayland tools
    grim slurp wl-clipboard flameshot
    waybar hyprpaper hyprlock hypridle cliphist wl-clip-persist
    swappy satty awww ydotool network-manager-applet blueman

    # VMs / labs / networking
    qemu-full libvirt virt-manager edk2-ovmf
    docker docker-compose
    wireguard-tools openvpn

    # Host security
    keepassxc tor proxychains-ng usbguard firejail

    # Fonts
    ttf-jetbrains-mono-nerd noto-fonts

    # AI coding agent (official extra package; no AUR entry needed)
    opencode
)

# Resolve virtual dependencies explicitly. pacman still prompts for a provider
# even with --noconfirm, so name the preferred implementation when no provider
# is installed yet.
if ! pacman -T qt6-multimedia-backend >/dev/null 2>&1; then
    PACKAGES+=(qt6-multimedia-ffmpeg)
fi
if ! pacman -T 'java-runtime>=17' >/dev/null 2>&1; then
    PACKAGES+=(jdk-openjdk)
fi

# The repo `rust` package conflicts with `rustup` (both provide cargo/rustc).
# If rustup is already installed, keep it and do not request the repo package.
if pacman -Qq rustup >/dev/null 2>&1; then
    info "rustup is installed; skipping the repo rust package"
    FILTERED_PACKAGES=()
    for pkg in "${PACKAGES[@]}"; do
        [[ "${pkg}" == "rust" ]] && continue
        FILTERED_PACKAGES+=("${pkg}")
    done
    PACKAGES=("${FILTERED_PACKAGES[@]}")
fi

info "Installing official packages"
retry 3 sudo pacman -S --needed --noconfirm --disable-download-timeout "${PACKAGES[@]}" || \
    fail "Official package installation failed after 3 attempts. Refresh your Arch mirrors (e.g. reflector --latest 20 --sort rate --save /etc/pacman.d/mirrorlist) and re-run; already-downloaded packages stay cached."

# ---------------------------------------------------------------------------
# 3. AUR helper: yay-bin
# ---------------------------------------------------------------------------
if ! command -v yay >/dev/null 2>&1; then
    info "Installing yay-bin AUR helper"
    YAY_TMP="$(mktemp -d)"
    git clone https://aur.archlinux.org/yay-bin.git "${YAY_TMP}/yay-bin"
    ( cd "${YAY_TMP}/yay-bin" && makepkg -si --noconfirm )
    rm -rf "${YAY_TMP}"
else
    info "yay already installed; skipping AUR helper build"
fi

# ---------------------------------------------------------------------------
# 4. AUR packages
# ---------------------------------------------------------------------------
AUR_PACKAGES=(
    google-chrome           # web browser
    burpsuite               # web proxy / pentest tool
    seclists                # wordlists -> /usr/share/seclists
    ffuf dirb whatweb       # web enumeration
    netexec responder trufflehog bloodhound
    evil-winrm-py           # WinRM shell (Python rewrite of evil-winrm)
    linux-exploit-suggester # local privilege escalation helper
    wlogout                 # Hyprland logout screen
)

info "Installing AUR packages with yay"
# --mflags "--nocheck" skips makepkg's check() phase. Some AUR packages run
# huge test suites there (neo4j-community, pulled by bloodhound, runs ~1 hour
# of Maven integration tests) that can exhaust a VM and look like a hang.
retry 2 yay -S --needed --noconfirm --mflags "--nocheck" "${AUR_PACKAGES[@]}" || \
    fail "AUR package installation failed. Check your network/mirrors and re-run."

# ---------------------------------------------------------------------------
# 5. HyDE (theme + dotfiles + Hyprland configuration)
#    We only run the restore step (-r): it deploys HyDE's dotfiles, its
#    dependencies, the theme colours and the Lua Hyprland state, without the
#    invasive pre-install that rewrites bootloader / pacman / display manager.
#    The HyDE installer may ask a couple of questions; run this script in an
#    interactive terminal.
# ---------------------------------------------------------------------------
if [[ ! -d "${HOME}/HyDE/.git" ]]; then
    info "Cloning HyDE"
    git clone --depth 1 https://github.com/HyDE-Project/HyDE.git "${HOME}/HyDE"
else
    info "Updating HyDE checkout"
    git -C "${HOME}/HyDE" pull --ff-only
fi

info "Restoring HyDE dotfiles and theme (this takes a while)"
( cd "${HOME}/HyDE/Scripts" && ./install.sh -r ) || \
    fail "HyDE restore failed. Fix the reported issue and re-run: (cd ~/HyDE/Scripts && ./install.sh -r)"

# ---------------------------------------------------------------------------
# 6. Hyprland user config: requested keybindings on top of HyDE
#    HyDE loads ~/.config/hypr/hyprland.lua LAST, so overrides here win.
# ---------------------------------------------------------------------------
HYPR_CONF="${HOME}/.config/hypr/hyprland.lua"
mkdir -p "$(dirname "${HYPR_CONF}")"

if [[ -f "${HYPR_CONF}" ]]; then
    cp "${HYPR_CONF}" "${HYPR_CONF}.bak.$(date +%Y%m%d%H%M%S)"
fi

info "Writing Hyprland overrides to ${HYPR_CONF}"
cat > "${HYPR_CONF}" <<'LUA'
-- Hyprland user overrides. HyDE loads this file last, after its own binds.
-- The bootstrap block keeps a plain `Hyprland` launch working: it loads
-- HyDE's entry point (~/.local/share/hypr/hyde.lua) when it isn't loaded yet.
if not hyde then
    local share = os.getenv("XDG_DATA_HOME") or (os.getenv("HOME") .. "/.local/share")
    local entry = share .. "/hypr/hyde.lua"
    local handle = io.open(entry, "r")
    if not handle then
        error("HyDE is not installed at " .. entry .. ". Run install.sh -r, or point Hyprland at your own config.")
    end
    handle:close()
    dofile(entry)
end

local mainMod = "SUPER"

-- Remove HyDE defaults that collide with the requested keymap.
-- hl.unbind() is case-sensitive and must match HyDE's bind string exactly.
hl.unbind("SUPER + Left")
hl.unbind("SUPER + Right")
hl.unbind("SUPER + J")
hl.unbind("SUPER + K")
hl.unbind("SUPER + L")
hl.unbind("SUPER + B")
hl.unbind("SUPER + E")
hl.unbind("SUPER + SHIFT + E")

-- SUPER + {LEFT,RIGHT}: move between workspaces
hl.bind("SUPER + Left", hl.dsp.focus({ workspace = "e-1" }), {
    description = "[Workspaces] previous workspace",
})
hl.bind("SUPER + Right", hl.dsp.focus({ workspace = "e+1" }), {
    description = "[Workspaces] next workspace",
})

-- SUPER + {h,j,k,l}: move focus between windows
hl.bind("SUPER + H", hl.dsp.focus({ direction = "left" }), {
    description = "[Windows] focus left",
})
hl.bind("SUPER + J", hl.dsp.focus({ direction = "down" }), {
    description = "[Windows] focus down",
})
hl.bind("SUPER + K", hl.dsp.focus({ direction = "up" }), {
    description = "[Windows] focus up",
})
hl.bind("SUPER + L", hl.dsp.focus({ direction = "right" }), {
    description = "[Windows] focus right",
})

-- SUPER + SHIFT + {1..9}: move the focused window to another workspace
for i = 1, 9 do
    hl.unbind("SUPER + SHIFT + " .. i)
    hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }), {
        description = "[Workspaces] move window to workspace " .. i,
    })
end

-- SUPER + SHIFT + q: close the focused window
hl.bind("SUPER + SHIFT + Q", hl.dsp.window.close(), {
    description = "[Windows] close focused window",
})

-- SUPER + b: open Firefox
hl.bind("SUPER + B", hl.dsp.exec_cmd("firefox"), {
    description = "[Apps] Firefox",
})

-- SUPER + Enter: Alacritty running tmux
hl.bind("SUPER + Return", hl.dsp.exec_cmd("alacritty -e tmux"), {
    description = "[Apps] Alacritty + tmux",
})

-- SUPER + E: Yazi file manager in Alacritty
hl.bind("SUPER + E", hl.dsp.exec_cmd("alacritty -e yazi"), {
    description = "[Apps] Yazi file manager",
})

-- SUPER + SHIFT + E: Dolphin (GUI file manager)
hl.bind("SUPER + SHIFT + E", hl.dsp.exec_cmd("dolphin"), {
    description = "[Apps] Dolphin file manager",
})

-- SUPER + Space: toggle between layouts (dwindle <-> master)
hl.bind("SUPER + SPACE", function()
    local current = hl.get_config("general.layout")
    local next_layout = (current == "dwindle") and "master" or "dwindle"
    hl.config({ ["general.layout"] = next_layout })
end, {
    description = "[Layouts] toggle dwindle/master",
})

-- CONTROL + Space: app launcher (HyDE's themed rofi app menu)
hl.bind("CONTROL + SPACE", hl.dsp.exec_cmd(hyde.sh.menu.apps()), {
    description = "[Launcher] app menu",
})
LUA

if command -v luac >/dev/null 2>&1; then
    luac -p "${HYPR_CONF}" || fail "Lua syntax error in ${HYPR_CONF}"
fi

# ---------------------------------------------------------------------------
# 7. Neovim configuration (https://github.com/chrisatdev/neovim-config)
# ---------------------------------------------------------------------------
NVIM_CFG_DIR="${HOME}/.config/nvim"
NVIM_CFG_REPO="https://github.com/chrisatdev/neovim-config.git"

info "Installing Neovim configuration from ${NVIM_CFG_REPO}"
mkdir -p "${HOME}/.config"

if [[ -d "${NVIM_CFG_DIR}/.git" ]]; then
    git -C "${NVIM_CFG_DIR}" pull --ff-only || \
        echo "WARN: could not fast-forward ${NVIM_CFG_DIR}; keeping the local checkout" >&2
elif [[ -e "${NVIM_CFG_DIR}" ]]; then
    NVIM_BACKUP="${NVIM_CFG_DIR}.bak.$(date +%Y%m%d%H%M%S)"
    mv "${NVIM_CFG_DIR}" "${NVIM_BACKUP}"
    echo "Existing ~/.config/nvim backed up to ${NVIM_BACKUP}"
    git clone "${NVIM_CFG_REPO}" "${NVIM_CFG_DIR}"
else
    git clone "${NVIM_CFG_REPO}" "${NVIM_CFG_DIR}"
fi

if command -v nvim >/dev/null 2>&1; then
    info "Installing Neovim plugins with lazy.nvim (headless)"
    nvim --headless "+Lazy! sync" +qa 2>/dev/null || \
        echo "WARN: headless Lazy sync failed; open nvim and run :LazySync manually" >&2
fi

# ---------------------------------------------------------------------------
# 8. zsh: autocompletion, autosuggestions, syntax highlighting, starship
#    HyDE sets ZDOTDIR=~/.config/zsh via ~/.zshenv, so after HyDE restore
#    the file zsh actually reads is ~/.config/zsh/.zshrc, not ~/.zshrc.
# ---------------------------------------------------------------------------
info "Configuring zsh"

if [[ -f "${HOME}/.config/zsh/.zshrc" ]]; then
    # HyDE already loads zsh plugins and starship from its own config;
    # only add the yazi wrapper to the file zsh actually reads.
    ZSH_RC="${HOME}/.config/zsh/.zshrc"
else
    ZSH_RC="${HOME}/.zshrc"
    touch "${ZSH_RC}"
    if ! grep -q "zsh-autosuggestions" "${ZSH_RC}"; then
        cat >> "${ZSH_RC}" <<'EOF'

# --- Added by the pentest workstation installer ---
autoload -Uz compinit && compinit
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh 2>/dev/null
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh 2>/dev/null
eval "$(starship init zsh)"
EOF
    fi
fi

if ! grep -q "yazi-cwd" "${ZSH_RC}"; then
    cat >> "${ZSH_RC}" <<'EOF'

# Yazi wrapper: cd to the last visited directory on exit
y() {
    local tmp="$(mktemp -t yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    local c="$(cat -- "$tmp")"
    [ -n "$c" ] && [ "$c" != "$PWD" ] && cd -- "$c"
    rm -f -- "$tmp"
}
EOF
fi

ZSH_BIN="$(command -v zsh || true)"
if [[ -n "${ZSH_BIN}" && "${SHELL}" != "${ZSH_BIN}" ]]; then
    info "Setting zsh as the login shell"
    sudo chsh -s "${ZSH_BIN}" "${USER}"
fi

# ---------------------------------------------------------------------------
# 9. Fastfetch: Chimera ASCII logo
#    HyDE restores ~/.config/fastfetch with a "preserve" flag, so this custom
#    config.jsonc survives future `install.sh -r` runs.
# ---------------------------------------------------------------------------
FF_DIR="${HOME}/.config/fastfetch"
mkdir -p "${FF_DIR}/logo"

info "Installing the Chimera fastfetch logo and config"
# Braille silhouette of the Chimera (lion + goat head + serpent tail).
# $1 selects the logo colour defined in config.jsonc.
cat > "${FF_DIR}/logo/chimera.txt" <<'FFLOGO'
$1⠀⠀⣠⣶⣿⢿⣶⣦⡀
⢀⣾⡿⠁⠀⠀⠈⢻⣷
⢸⣿⠁⠀⠀⠀⠀⣸⡿⠀⠀⠀⠀⠀⠐⠋⠉⠙⠻⢷⣦⡀⠘⣦
⢿⣿⠀⠀⠀⠀⣾⠋⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠻⣿⣄⢸⣧
⢸⣿⣧⠀⠀⠀⠻⣄⣀⣀⣀⡀⠀⠀⠀⠀⠀⠘⢶⣶⣤⣿⣿⣾⣿⡄
⠀⢻⣿⣧⡀⠀⠀⠈⠉⠛⠛⠛⠳⠄⠀⠀⠀⠀⢠⣿⣿⣿⣿⣿⣽⣿⣄
⠀⠀⠹⣿⣿⣦⣀⠀⠀⠀⠀⣀⣀⣀⠀⠀⠀⠀⣿⣿⣿⣿⣿⠿⣿⣿⣿⡇
⠀⠀⠀⠈⠻⣿⣿⣷⣄⣰⣿⠟⠛⠻⣿⣆⠀⠸⣿⣿⣿⣿⡇⠀⠺⠏⠁
⠀⠀⠀⠀⠀⠈⠻⣿⣿⣿⠁⠀⠀⠀⠸⣿⡇⢸⣿⣿⣿⠿⣛⣀⣤⣤⣀⡀
⠀⠀⠀⠀⠀⠀⠀⢻⣿⣿⡀⠀⠀⠀⢀⣿⡇⢸⣿⡿⣨⣿⣿⢟⣿⣿⣿⣿⣦⣄
⠀⠀⠀⠀⠀⠀⠀⣸⣿⣿⠁⠀⠀⢀⣾⣿⣧⡼⣫⢾⣿⣿⣿⣾⣿⣿⣿⣿⣿⣿⣿⣿⣶
⠀⠀⠀⠀⠀⣀⣼⣿⣿⡟⣀⣠⣴⣿⣿⣿⣿⣿⣷⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⠛⢿⠟
⠀⠀⢀⣴⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣀⡄
⠀⣰⣿⡿⠋⣡⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡏⠉⢿⡿⠃
⢠⣿⡟⠀⢀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
⠈⣿⣷⣤⣼⣿⣿⣿⣿⡟⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠃⠉
⠀⠈⢛⣿⣿⣿⣿⡿⠟⠈⠻⣿⣿⣿⡇⠉⣹⣿⣿⣿⣿⠿⢿⣫⣾⣿⣷⡄
⠀⢠⣿⣿⠟⠉⠁⠀⠀⠀⣰⣿⣿⠟⠁⠀⠘⢿⣿⣿⣿⠀⠈⠻⢿⣿⣿⣿⡄
⠀⣼⣿⡏⠀⠀⠀⠀⠀⠀⠙⢿⣿⣄⠀⠀⠀⠀⢻⣿⣿⣇⠀⠀⠀⠙⠻⣿⣿⣦
⠀⣿⣿⣿⣶⡄⠀⠀⠀⠀⠀⠈⠻⢿⣿⡿⠆⠀⠀⢿⣿⣿⣦⣤⡀⠀⠀⠙⠻⣿⣿⣿⣷⡄
⠀⠈⠉⠉⠁⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠻⠿⠿⠿⠟⠀⠀⠀⠀⠀⠉⠉
FFLOGO

if [[ -f "${FF_DIR}/config.jsonc" ]] && ! grep -q "chimera.txt" "${FF_DIR}/config.jsonc"; then
    cp "${FF_DIR}/config.jsonc" "${FF_DIR}/config.jsonc.bak.$(date +%Y%m%d%H%M%S)"
fi

if [[ ! -f "${FF_DIR}/config.jsonc" ]] || ! grep -q "chimera.txt" "${FF_DIR}/config.jsonc"; then
    cat > "${FF_DIR}/config.jsonc" <<'FFCONF'
{
  "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": {
    "type": "file",
    "source": "~/.config/fastfetch/logo/chimera.txt",
    "padding": {
      "top": 0,
      "left": 0,
      "right": 2
    },
    "color": {
      "1": "yellow",
      "2": "green",
      "3": "red",
      "4": "cyan"
    }
  },
  "display": {
    "separator": " : "
  },
  "modules": [
    {
      "type": "command",
      "key": "  󰁘",
      "keyColor": "blue",
      "text": "splash=$(hyprctl splash);echo $splash"
    },
    {
      "type": "custom",
      "format": "┌──────────────────────────────────────────┐"
    },
    {
      "type": "chassis",
      "key": "  󰇺 Chassis",
      "format": "{1} {2} {3}"
    },
    {
      "type": "os",
      "key": "  󰣇 OS",
      "format": "{2}",
      "keyColor": "red"
    },
    {
      "type": "kernel",
      "key": "   Kernel",
      "format": "{2}",
      "keyColor": "red"
    },
    {
      "type": "packages",
      "key": "  󰏗 Packages",
      "keyColor": "green"
    },
    {
      "type": "display",
      "key": "  󰍹 Display",
      "format": "{1}x{2} @ {3}Hz [{7}]",
      "keyColor": "green"
    },
    {
      "type": "terminal",
      "key": "   Terminal",
      "keyColor": "yellow"
    },
    {
      "type": "wm",
      "key": "  󱗃 WM",
      "format": "{2}",
      "keyColor": "yellow"
    },
    {
      "type": "custom",
      "format": "└──────────────────────────────────────────┘"
    },
    "break",
    {
      "type": "title",
      "key": "  ",
      "format": "{6} {7} {8}"
    },
    {
      "type": "custom",
      "format": "┌──────────────────────────────────────────┐"
    },
    {
      "type": "cpu",
      "format": "{1} @ {7}",
      "key": "   CPU",
      "keyColor": "blue"
    },
    {
      "type": "gpu",
      "format": "{1} {2}",
      "key": "  󰊴 GPU",
      "keyColor": "blue"
    },
    {
      "type": "gpu",
      "format": "{3}",
      "key": "   GPU Driver",
      "keyColor": "magenta"
    },
    {
      "type": "memory",
      "key": "  󰍛 Memory ",
      "keyColor": "magenta"
    },
    {
      "type": "disk",
      "key": "  󱦟 OS Age ",
      "folders": "/",
      "keyColor": "red",
      "format": "{days} days"
    },
    {
      "type": "uptime",
      "key": "  󱫐 Uptime ",
      "keyColor": "red"
    },
    {
      "type": "custom",
      "format": "└──────────────────────────────────────────┘"
    },
    {
      "type": "colors",
      "paddingLeft": 2,
      "symbol": "circle"
    },
    "break"
  ]
}
FFCONF
fi

# ---------------------------------------------------------------------------
# 10. Services, pipx tools and tmux plugin manager
# ---------------------------------------------------------------------------
info "Enabling base services"
for unit in NetworkManager.service bluetooth.service docker.service libvirtd.service; do
    if systemctl list-unit-files --no-legend "${unit}" 2>/dev/null | grep -q .; then
        sudo systemctl enable --now "${unit}" || \
            echo "WARN: could not enable ${unit}" >&2
    fi
done

if ! command -v pwncat-cs >/dev/null 2>&1 && command -v pipx >/dev/null 2>&1; then
    info "Installing pwncat-cs with pipx"
    pipx install pwncat-cs 2>/dev/null || \
        echo "WARN: pwncat-cs install failed; run later: pipx install pwncat-cs" >&2
fi

info "Adding ${USER} to docker/libvirt/kvm groups"
for grp in docker libvirt kvm; do
    if getent group "${grp}" >/dev/null 2>&1; then
        sudo usermod -aG "${grp}" "${USER}"
    fi
done

if [[ ! -d "${HOME}/.tmux/plugins/tpm" ]]; then
    info "Installing tmux plugin manager (TPM)"
    git clone https://github.com/tmux-plugins/tpm "${HOME}/.tmux/plugins/tpm" || \
        echo "WARN: could not clone tmux-plugins/tpm" >&2
fi
if [[ -f "${HOME}/.tmux.conf" ]]; then
    grep -q "tmux/plugins/tpm/tpm" "${HOME}/.tmux.conf" || \
        echo "run '~/.tmux/plugins/tpm/tpm'" >> "${HOME}/.tmux.conf"
else
    echo "run '~/.tmux/plugins/tpm/tpm'" > "${HOME}/.tmux.conf"
fi

if [[ ! -d /root/.tmux/plugins/tpm ]]; then
    sudo mkdir -p /root/.tmux/plugins
    sudo git clone https://github.com/tmux-plugins/tpm /root/.tmux/plugins/tpm || \
        echo "WARN: could not clone tmux-plugins/tpm for root" >&2
fi

# ---------------------------------------------------------------------------
# 11. Mirror user configuration to root
#     Makes `sudo -i` / `su -` show the same zsh, starship, neovim, tmux and
#     terminal configuration as the normal user.
# ---------------------------------------------------------------------------
info "Mirroring user configuration to root"

# Symlink src into /root, backing up an existing real file/directory first.
link_root() {
    local src="$1" dst="$2"
    [[ -e "${src}" || -L "${src}" ]] || return 0
    sudo mkdir -p "$(dirname "${dst}")"
    if [[ -e "${dst}" && ! -L "${dst}" ]]; then
        sudo mv "${dst}" "${dst}.bak.$(date +%Y%m%d%H%M%S)"
    fi
    sudo ln -sfn "${src}" "${dst}"
}

# zsh: mirror the HyDE layout (ZDOTDIR=~/.config/zsh) entry by entry, keeping
# a real directory for root so its history/compdump never touch user files.
link_root "${HOME}/.zshenv" "/root/.zshenv"
if [[ -d "${HOME}/.config/zsh" ]]; then
    sudo mkdir -p /root/.config/zsh
    shopt -s nullglob dotglob
    for entry in "${HOME}/.config/zsh"/*; do
        base="$(basename "${entry}")"
        case "${base}" in
            .zsh_history|.zsh_history.*|.zcompdump|.zcompdump*|.zhistory) continue ;;
        esac
        link_root "${entry}" "/root/.config/zsh/${base}"
    done
    shopt -u nullglob dotglob
else
    link_root "${HOME}/.zshrc" "/root/.zshrc"
fi

# starship (HyDE reads ~/.config/starship/starship.toml; classic ~/.config/starship.toml)
link_root "${HOME}/.config/starship" "/root/.config/starship"
link_root "${HOME}/.config/starship.toml" "/root/.config/starship.toml"

# neovim, tmux and other app configs
link_root "${HOME}/.config/nvim" "/root/.config/nvim"
for cfg in alacritty fastfetch bat yazi lazygit; do
    link_root "${HOME}/.config/${cfg}" "/root/.config/${cfg}"
done
link_root "${HOME}/.tmux.conf" "/root/.tmux.conf"
link_root "${HOME}/.config/zsh/.zshrc" "/root/.zshrc"

# zsh as root's login shell too
if [[ -n "${ZSH_BIN:-}" ]]; then
    sudo chsh -s "${ZSH_BIN}" root || \
        echo "WARN: could not set zsh as root's login shell" >&2
fi

# ---------------------------------------------------------------------------
# 12. Final notes
# ---------------------------------------------------------------------------
cat <<EOF

===========================================================================
Setup complete.

  Start Hyprland from a TTY with:
      Hyprland -c \${XDG_DATA_HOME:-\$HOME/.local/share}/hypr/hyde.lua
  or through HyDE's session manager:
      start-hyprland

  Keybindings configured in ~/.config/hypr/hyprland.lua:
      SUPER + LEFT/RIGHT        move between workspaces
      SUPER + H/J/K/L           move focus between windows
      SUPER + SHIFT + 1..9      move focused window to workspace
      SUPER + SHIFT + Q         close focused window
      SUPER + B                 Firefox
      SUPER + Enter             Alacritty running tmux
      SUPER + E                 Yazi file manager (Alacritty)
      SUPER + SHIFT + E         Dolphin file manager (GUI)
      SUPER + Space             toggle dwindle/master layout
      CONTROL + Space           app launcher

  Neovim config:
      ~/.config/nvim (chrisatdev/neovim-config)
      If the headless plugin sync failed, open nvim and run :LazySync

  Fastfetch:
      ~/.config/fastfetch/config.jsonc + logo/chimera.txt
      Run `fastfetch` to see the Chimera logo with system info

  Wordlists:
      /usr/share/seclists

  Extras installed:
      CLI: ripgrep fd bat eza zoxide lazygit tldr fzf zellij fastfetch
      Files: yazi (+ chafa/ffmpegthumbnailer/poppler previews), dolphin
      Labs: docker, qemu-full + libvirt + virt-manager
      Pentest: nmap, ffuf, gobuster, dirb, nikto, whatweb, sqlmap,
               hashcat, impacket, netexec, responder, bettercap,
               metasploit, zaproxy, trufflehog, bloodhound, evil-winrm-py
      Security: keepassxc, librewolf, tor, proxychains-ng, usbguard, firejail
      tmux plugins: ~/.tmux/plugins/tpm (press prefix + I inside tmux)

  Root defaults:
      zsh is root's login shell and mirrors your ~/.config/zsh, starship,
      neovim, tmux, alacritty, fastfetch, bat, yazi and lazygit configs.
      Use `sudo -i` to get the full root shell with your prompt/plugins.

  Log out and back in for the docker/libvirt/kvm group membership and zsh.
  Reboot before your first Hyprland session.
===========================================================================
EOF
