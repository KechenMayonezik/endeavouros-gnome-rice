#!/usr/bin/env bash
# ============================================================================
# EndeavourOS + GNOME (Wayland) Automated Rice Installer — "SimpleDark"
# Idempotent & safe: backs up existing configs and dconf before applying.
# ============================================================================

set -euo pipefail

# Colors for terminal output
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()    { echo -e "${BLUE}[INFO]${NC} $*"; }
success() { echo -e "${GREEN}[OK]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }

# ----------------------------------------------------------------------------
# 1. Pre-flight Safety Checks
# ----------------------------------------------------------------------------
if [[ "${EUID}" -eq 0 ]]; then
    error "Do NOT run this script as root. Run it as your normal user (sudo will be prompted when needed)."
    exit 1
fi

if ! command -v yay >/dev/null 2>&1; then
    error "'yay' was not found. Please install yay first (EndeavourOS includes yay by default)."
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_DIR="${HOME}/.config_backup_${TIMESTAMP}"
DCONF_BACKUP="${HOME}/.dconf_backup_${TIMESTAMP}.conf"

# ----------------------------------------------------------------------------
# 2. Backup Existing User Configs & GNOME dconf Settings
# ----------------------------------------------------------------------------
info "Creating backup directory at ${BACKUP_DIR}..."
mkdir -p "${BACKUP_DIR}"

backup_if_exists() {
    local target="$1"
    if [[ -e "${target}" ]]; then
        cp -a "${target}" "${BACKUP_DIR}/"
    fi
}

backup_if_exists "${HOME}/.config/gtk-3.0"
backup_if_exists "${HOME}/.config/gtk-4.0"
backup_if_exists "${HOME}/.config/ghostty"
backup_if_exists "${HOME}/.config/fastfetch"
backup_if_exists "${HOME}/.config/starship.toml"
backup_if_exists "${HOME}/.zshrc"
backup_if_exists "${HOME}/.local/share/themes/SimpleDark"

if command -v dconf >/dev/null 2>&1; then
    info "Backing up current GNOME dconf settings to ${DCONF_BACKUP}..."
    dconf dump / > "${DCONF_BACKUP}"
    success "dconf backup saved."
else
    warn "dconf not found yet; skipping pre-install dconf dump."
fi

# ----------------------------------------------------------------------------
# 3. Install Packages, Fonts, Themes & gext via yay
# ----------------------------------------------------------------------------
info "Installing packages, fonts, icon/cursor themes, and GNOME tools via yay..."

PACKAGES=(
    # Terminal, Shell & CLI utilities
    ghostty
    zsh
    zsh-autosuggestions
    zsh-syntax-highlighting
    starship
    fastfetch
    eza
    bat

    # GNOME & Extension dependencies
    gnome-tweaks
    gnome-shell-extensions
    dconf
    libgtop
    lm_sensors
    gnome-extensions-cli

    # Fonts
    inter-font
    ttf-jetbrains-mono-nerd

    # GTK, Icon & Cursor themes (AUR)
    whitesur-gtk-theme
    whitesur-icon-theme
    bibata-cursor-theme-bin
)

yay -S --needed --noconfirm "${PACKAGES[@]}"
success "All packages installed."

# Refresh font cache
info "Refreshing font cache..."
fc-cache -f >/dev/null 2>&1 || true

# ----------------------------------------------------------------------------
# 4. Install & Enable GNOME Shell Extensions
# ----------------------------------------------------------------------------
info "Installing and enabling GNOME Shell extensions..."

EXTENSIONS=(
    "user-theme@gnome-shell-extensions.gcampax.github.com"
    "dash-to-dock@micxgx.gmail.com"
    "blur-my-shell@aunetx"
    "rounded-window-corners@fxgn"
    "logomenu@aryan_k"
    "window-title-is-back@fthx"
    "Vitals@CoreCoding.com"
    "appindicatorsupport@rgcjonas.gmail.com"
    "desktop-widgets@r3nhick"
    "just-perfection-desktop@just-perfection"
)

for uuid in "${EXTENSIONS[@]}"; do
    if [[ "${uuid}" != "user-theme@gnome-shell-extensions.gcampax.github.com" ]]; then
        if command -v gext >/dev/null 2>&1; then
            info "Installing extension: ${uuid}"
            gext install "${uuid}" || warn "Could not install ${uuid} automatically (may already be installed or require manual update for your GNOME version)."
        else
            warn "'gext' not found in PATH; install ${uuid} via Extension Manager."
        fi
    fi

    if command -v gnome-extensions >/dev/null 2>&1; then
        gnome-extensions enable "${uuid}" 2>/dev/null || warn "Could not enable ${uuid} yet (will activate after Wayland re-login)."
    fi
done

success "Extensions processed."

# ----------------------------------------------------------------------------
# 5. Deploy Dotfiles, GTK3/GTK4 CSS & Custom GNOME Shell Theme
# ----------------------------------------------------------------------------
info "Deploying configuration files and themes..."

mkdir -p \
    "${HOME}/.config/gtk-3.0" \
    "${HOME}/.config/gtk-4.0" \
    "${HOME}/.config/ghostty" \
    "${HOME}/.config/fastfetch" \
    "${HOME}/.local/share/themes/SimpleDark/gnome-shell"

cp -f "${SCRIPT_DIR}/config/gtk-3.0/gtk.css" "${HOME}/.config/gtk-3.0/gtk.css"
cp -f "${SCRIPT_DIR}/config/gtk-4.0/gtk.css" "${HOME}/.config/gtk-4.0/gtk.css"
cp -f "${SCRIPT_DIR}/config/ghostty/config" "${HOME}/.config/ghostty/config"
cp -f "${SCRIPT_DIR}/config/fastfetch/config.jsonc" "${HOME}/.config/fastfetch/config.jsonc"
cp -f "${SCRIPT_DIR}/config/starship.toml" "${HOME}/.config/starship.toml"
cp -f "${SCRIPT_DIR}/home/.zshrc" "${HOME}/.zshrc"
cp -f "${SCRIPT_DIR}/themes/SimpleDark/gnome-shell/gnome-shell.css" \
      "${HOME}/.local/share/themes/SimpleDark/gnome-shell/gnome-shell.css"

# Ensure Flatpak apps (if installed) can read GTK themes & icons
if command -v flatpak >/dev/null 2>&1; then
    info "Granting Flatpak apps read-only access to GTK/icon themes..."
    flatpak override --user --filesystem=xdg-config/gtk-3.0:ro || true
    flatpak override --user --filesystem=xdg-config/gtk-4.0:ro || true
    flatpak override --user --filesystem=~/.local/share/themes:ro || true
    flatpak override --user --filesystem=~/.local/share/icons:ro || true
fi

success "Dotfiles and themes deployed."

# ----------------------------------------------------------------------------
# 6. Apply GNOME Settings (dconf & gsettings)
# ----------------------------------------------------------------------------
info "Loading GNOME dconf configuration..."
dconf load / < "${SCRIPT_DIR}/dconf/gnome-rice.dconf"

# Explicitly enforce core interface settings via gsettings
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface gtk-theme 'WhiteSur-Dark'
gsettings set org.gnome.desktop.interface icon-theme 'WhiteSur-dark'
gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Classic'
gsettings set org.gnome.desktop.interface font-name 'Inter 10'
gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 10'
gsettings set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'

success "GNOME settings applied."

# ----------------------------------------------------------------------------
# 7. Switch Default Shell to Zsh (if not already)
# ----------------------------------------------------------------------------
ZSH_PATH="$(command -v zsh)"
if [[ "${SHELL}" != "${ZSH_PATH}" ]]; then
    info "Changing default login shell to Zsh (${ZSH_PATH})..."
    chsh -s "${ZSH_PATH}" || warn "Could not change default shell automatically. Run: chsh -s ${ZSH_PATH}"
fi

# ----------------------------------------------------------------------------
# 8. Final Post-Install Instructions
# ----------------------------------------------------------------------------
echo ""
echo -e "${GREEN}============================================================================${NC}"
echo -e "${GREEN}  EndeavourOS GNOME Rice (SimpleDark) installation complete!${NC}"
echo -e "${GREEN}============================================================================${NC}"
echo ""
echo "Backups saved to:"
echo "  - Configs : ${BACKUP_DIR}"
echo "  - dconf   : ${DCONF_BACKUP}"
echo ""
echo "Next steps:"
echo "  1. Log out and log back in (or reboot) to reload the GNOME Wayland session"
echo "     and activate all newly installed extensions + the SimpleDark shell theme."
echo "  2. Apply your preferred dark coastal/dusk wallpaper in GNOME Settings -> Appearance."
echo "  3. Place your custom Fastfetch image at:"
echo "       ~/.config/fastfetch/avatar.png"
echo "     (Until you add an image, fastfetch will display without the left picture.)"
echo "  4. Press Super + W (or run: gnome-extensions prefs desktop-widgets@r3nhick)"
echo "     to add and position the GitHub Commits, Calendar, Screen Time, and Weather"
echo "     desktop widgets on the right side of your desktop."
echo "  5. Verify all extensions are active via 'gnome-extensions list --enabled'."
echo ""
