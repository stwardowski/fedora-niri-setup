#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export PATH="$HOME/.local/bin:$PATH"

echo "=== [1/8] Debloating Gnome ==="
sudo dnf remove -y --noautoremove \
  gnome-software gnome-tour gnome-maps gnome-weather gnome-contacts \
  gnome-clocks gnome-calendar gnome-characters gnome-font-viewer \
  gnome-logs gnome-boxes gnome-connections gnome-disk-utility \
  gnome-system-monitor gnome-text-editor totem rhythmbox cheese \
  simple-scan yelp baobab snapshot decibels showtime mediawriter \
  blueman network-manager-applet firefox ptyxis \
  brltty orca speech-dispatchers \
  gnome-remote-desktop gnome-user-docs gnome-user-share \
  gnome-browser-connector gnome-initial-setup rygel \
  ibus-anthy ibus-chewing ibus-hangul ibus-libpinyin ibus-m17n ibus-typing-booster \
  qemu-guest-agent spice-vdagent spice-webdavd virtualbox-guest-additions \
  open-vm-tools-desktop hyperv-daemons 2>/dev/null || true

echo "=== [2/8] Installing cool software (base+rpmFusion+videocodec) ==="
sudo dnf install -y \
  "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm" \
  "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm"

sudo dnf config-manager setopt fedora-cisco-openh264.enabled=1 || true

PKGS_WM=(
  niri noctalia noctalia-shell xwayland-satellite gdm
  xdg-desktop-portal-gtk xdg-desktop-portal-gnome
  brightnessctl playerctl wl-clipboard pavucontrol tuned-ppd
)

PKGS_SYS=(
  nautilus gnome-keyring gvfs gvfs-mtp gvfs-smb
  alacritty fastfetch colloid-gtk-theme papirus-icon-theme
)

PKGS_APPS=(
  loupe vlc libreoffice libreoffice-langpack-pl
  qbittorrent moonlight-qt obs-studio krita
  steam wine winetricks
)

PKGS_DEV=(
  gcc make openssl-devel pkg-config
)

sudo dnf install -y --skip-unavailable \
  "${PKGS_WM[@]}" "${PKGS_SYS[@]}" "${PKGS_APPS[@]}" "${PKGS_DEV[@]}"

echo "=== [3/8] Cool font (Maple Mono Nerd Font) ==="
mkdir -p ~/.local/share/fonts/MapleMono-NF
FONT_URL="https://github.com/subframe7536/maple-font/releases/latest/download/MapleMono-NF.zip"
curl -fL "$FONT_URL" -o /tmp/MapleMono-NF.zip
unzip -o /tmp/MapleMono-NF.zip -d ~/.local/share/fonts/MapleMono-NF/
rm -f /tmp/MapleMono-NF.zip
fc-cache -fv

echo "=== [4/8] Installing Zed editor ==="
ZED_URL="https://zed.dev/install.sh"
curl -fL "$ZED_URL" | sh

echo "=== [5/8] Installing Flatpak stuff  ==="
FLAT_URL="https://dl.flathub.org/repo/"
flatpak remote-add --if-not-exists flathub "$FLAT_URL"
flatpak install -y flathub \
  app.zen_browser.zen \
  com.discordapp.Discord \
  org.blender.Blender

echo "=== [6/8] Installing Devbox and cool cli utils ==="
if ! command -v devbox &> /dev/null; then
  DEVBOX_URL="https://get.jetify.com/devbox"
  curl -fsSL "$DEVBOX_URL" | bash -s -- -f
fi

devbox global add \
  starship gh btop ripgrep fd jq fzf tealdeer \
  direnv nix-direnv tree yazi helix basedpyright ruff uv

eval "$(devbox global shellenv --recompute)"
echo "=== [7/8] Niri/Noctalia setup + stystem config ==="
mkdir -p ~/.config/niri
cp "$SCRIPT_DIR/niri/config.kdl" ~/.config/niri/config.kdl
mkdir -p ~/.config/noctalia
cp "$SCRIPT_DIR/noctalia/settings.toml" ~/.config/noctalia/settings.toml
cp "$SCRIPT_DIR/noctalia/wallpaper.jpg" ~/.config/noctalia/wallpaper.jpg

#sets media players
xdg-mime default org.gnome.Loupe.desktop image/jpeg image/png image/gif image/webp image/bmp image/tiff image/avif image/svg+xml || true
xdg-mime default vlc.desktop audio/mpeg audio/flac audio/x-wav audio/ogg audio/opus audio/aac audio/mp4 video/mp4 video/x-matroska video/webm video/quicktime video/x-msvideo video/mpeg || true

sudo systemctl enable gdm
sudo mkdir -p /etc/systemd/logind.conf.d
gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark'
gsettings set org.gnome.desktop.interface gtk-theme 'Colloid' || true

echo "=== [8/8] Configuring bashrc + Bonus! Git setup (if not set up already) ==="
if ! grep -q "devbox global shellenv" ~/.bashrc; then
  cat << 'EOF' >> ~/.bashrc
export PATH="$HOME/.local/bin:$PATH"
export GDK_BACKEND=wayland
eval "$(devbox global shellenv)"
export FZF_DEFAULT_COMMAND="fd --type f --hidden --exclude .git"
eval "$(fzf --bash)"
eval "$(direnv hook bash)"
eval "$(starship init bash)"
alias up="sudo dnf upgrade --refresh && flatpak update -y && devbox global update"
EOF
fi

git config --global init.defaultBranch main
git config --global pull.rebase false

if [ -z "$(git config --global user.name || true)" ]; then
  read -rp "Enter your Git name: " GIT_NAME
  git config --global user.name "$GIT_NAME"
fi

if [ -z "$(git config --global user.email || true)" ]; then
  read -rp "Enter your Git email: " GIT_EMAIL
  git config --global user.email "$GIT_EMAIL"
fi

if command -v gh &> /dev/null && ! gh auth status &> /dev/null; then
  gh auth login -p https -w
  gh auth setup-git
fi

echo "=== Done. ==="
