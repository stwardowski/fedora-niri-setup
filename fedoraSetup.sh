#!/usr/bin/env bash
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"

echo "=== [0/11] Removing GNOME bloat ==="
sudo dnf remove -y --noautoremove \
  gnome-software gnome-tour gnome-maps gnome-weather gnome-contacts \
  gnome-clocks gnome-calendar gnome-characters gnome-font-viewer \
  gnome-logs gnome-boxes gnome-connections gnome-disk-utility \
  gnome-system-monitor gnome-text-editor totem rhythmbox cheese \
  simple-scan yelp baobab loupe snapshot decibels showtime \
  mediawriter tracker tracker-miners localsearch tinysparql 2>/dev/null || true

echo "=== [1/11] Installing Niri, Noctalia, media tools, and GUI apps via DNF ==="

sudo dnf install -y --skip-unavailable \
  niri \
  gedit \
  noctalia \
  noctalia-shell \
  xwayland-satellite \
  lightdm \
  lightdm-gtk-greeter \
  xdg-desktop-portal-gtk \
  xdg-desktop-portal-gnome \
  brightnessctl \
  playerctl \
  wl-clipboard \
  cliphist \
  fuzzel \
  pavucontrol \
  swww \
  swaylock \
  swayidle \
  grim \
  slurp \
  satty \
  gammastep \
  tuned-ppd \
  imv \
  mpv \
  vlc \
  qimgv \
  alacritty \
  qbittorrent \
  moonlight-qt \
  obs-studio \
  steam \
  krita \
  wine \
  winetricks \
  nautilus \
  gnome-keyring \
  gvfs \
  gvfs-mtp \
  gvfs-smb \
  libreoffice \
  libreoffice-langpack-pl \
  gcc \
  make \
  openssl-devel \
  pkg-config \
  fastfetch \
  colloid-gtk-theme \
  colloid-icon-theme

echo "=== [2/11] Installing Maple Mono Nerd Font ==="
mkdir -p ~/.local/share/fonts/MapleMono-NF
FONT_URL="https://github.com""/subframe7536/maple-font/releases/latest/download/MapleMono-NF.zip"
curl -fL "$FONT_URL" -o /tmp/MapleMono-NF.zip
unzip -o /tmp/MapleMono-NF.zip -d ~/.local/share/fonts/MapleMono-NF/
rm -f /tmp/MapleMono-NF.zip
fc-cache -fv

echo "=== [3/11] Installing Zed editor ==="
ZED_URL="https://zed.dev""/install.sh"
curl -fL "$ZED_URL" | sh

echo "=== [4/11] Setting up Flathub and installing Flatpak apps ==="
FLAT_URL="https://dl.flathub.org/repo/"
flatpak remote-add --if-not-exists flathub "$FLAT_URL"
flatpak install -y flathub \
  app.zen_browser.zen \
  com.discordapp.Discord \
  org.blender.Blender

echo "=== [5/11] Installing Devbox ==="
if ! command -v devbox &> /dev/null; then
  DEVBOX_URL="https://get.jetify.com/devbox"
  curl -fsSL "$DEVBOX_URL" | bash -s -- -f
fi

echo "=== [6/11] Installing CLI tools, Helix, Yazi, and Python LSP via Devbox ==="
devbox global add \
  starship \
  gh \
  btop \
  ripgrep \
  fd \
  jq \
  fzf \
  tealdeer \
  direnv \
  nix-direnv \
  tree \
  yazi \
  helix \
  basedpyright \
  ruff \
  uv

eval "$(devbox global shellenv --recompute)"

echo "=== [7/11] Writing Niri configuration (~/.config/niri/config.kdl) ==="
mkdir -p ~/.config/niri
cat << 'EOF' > ~/.config/niri/config.kdl
spawn-at-startup "noctalia"
spawn-at-startup "xwayland-satellite"
spawn-at-startup "wl-paste" "--watch" "cliphist" "store"

prefer-no-csd

input {
    keyboard {
        xkb {
            layout "pl"
        }
        track-layout "window"
    }
    touchpad {
        tap
        drag true
        drag-lock
        natural-scroll
    }
    mouse {
        accel-profile "flat"
        natural-scroll
    }
    trackpoint {
    }
}

// Display scaling (change 1.0 to e.g. 1.25 for HiDPI panels)
output "eDP-1" {
    scale 1.15
}

layout {
    gaps 12

    center-focused-column "never"
    background-color "transparent"

    preset-column-widths {
        proportion 0.33333
        proportion 0.5
        proportion 0.66667
    }
    default-column-width { proportion 0.5; }

    focus-ring {
        width 2
        active-color "#7aa2f7"
        inactive-color "#1a1b2600"
    }

    border { off; }
}

animations {
    slowdown 0.7
}

binds {
    // Launchers
    "Mod+Return" { spawn "alacritty"; }
    "Mod+Space" { spawn "noctalia" "msg" "panel-toggle" "launcher"; }
    "Mod+B" { spawn "flatpak" "run" "app.zen_browser.zen"; }
    "Mod+E" { spawn "nautilus"; }

    // Window management
    "Mod+Q" { close-window; }
    "Mod+F" { maximize-column; }
    "Mod+Shift+F" { fullscreen-window; }
    "Mod+W" { toggle-column-tabbed-display; }
    "Mod+V" { toggle-window-floating; }

    // Focus
    Mod+Left  { focus-column-left; }
    Mod+Right { focus-column-right; }
    Mod+Down  { focus-window-down; }
    Mod+Up    { focus-window-up; }

    // Move
    Mod+Shift+Left  { move-column-left; }
    Mod+Shift+Right { move-column-right; }
    Mod+Shift+Down  { move-window-down; }
    Mod+Shift+Up    { move-window-up; }

    // Sizing
    Mod+Ctrl+Left  { set-column-width "-10%"; }
    Mod+Ctrl+Right { set-column-width "+10%"; }
    "Mod+R" { switch-preset-column-width; }

    // Workspaces
    "Mod+1" { focus-workspace 1; }
    "Mod+2" { focus-workspace 2; }
    "Mod+3" { focus-workspace 3; }
    "Mod+4" { focus-workspace 4; }
    "Mod+5" { focus-workspace 5; }
    "Mod+Shift+1" { move-column-to-workspace 1; }
    "Mod+Shift+2" { move-column-to-workspace 2; }
    "Mod+Shift+3" { move-column-to-workspace 3; }
    "Mod+Shift+4" { move-column-to-workspace 4; }
    "Mod+Shift+5" { move-column-to-workspace 5; }

    // Screenshots
    "Print" { screenshot; }
    "Mod+Print" { screenshot-window; }
    "Ctrl+Print" { screenshot-screen; }

    // Help & session
    "Mod+Shift+Slash" { show-hotkey-overlay; }
    "Mod+Shift+E" { quit; }

    // Media & brightness keys
    "XF86AudioRaiseVolume" { spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "5%+"; }
    "XF86AudioLowerVolume" { spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "5%-"; }
    "XF86AudioMute" { spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle"; }
    "XF86AudioPlay" { spawn "playerctl" "play-pause"; }
    "XF86AudioNext" { spawn "playerctl" "next"; }
    "XF86AudioPrev" { spawn "playerctl" "previous"; }
    "XF86MonBrightnessUp" { spawn "brightnessctl" "set" "5%+"; }
    "XF86MonBrightnessDown" { spawn "brightnessctl" "set" "5%-"; }
}
EOF

echo "=== [8/11] Configuring mpv and default MIME applications ==="
mkdir -p ~/.config/mpv
cat << 'EOF' > ~/.config/mpv/mpv.conf
hwdec=auto-safe
keep-open=yes
save-position-on-quit=yes
EOF

xdg-mime default imv.desktop image/jpeg image/png image/gif image/webp image/bmp image/tiff image/avif image/svg+xml || true
xdg-mime default mpv.desktop audio/mpeg audio/flac audio/x-wav audio/ogg audio/opus audio/aac audio/mp4 || true
xdg-mime default vlc.desktop video/mp4 video/x-matroska video/webm video/quicktime video/x-msvideo video/mpeg || true

echo "=== [9/11] Enabling lightweight display manager (LightDM) ==="
if command -v lightdm &> /dev/null; then
  sudo systemctl disable gdm || true
  sudo systemctl enable lightdm
else
  sudo systemctl enable gdm || true
fi

echo "=== [10/11] Configuring power button and Colloid themes ==="
sudo mkdir -p /etc/systemd/logind.conf.d
cat << 'EOF' | sudo tee /etc/systemd/logind.conf.d/power-key.conf > /dev/null
[Login]
HandlePowerKey=poweroff
EOF

gsettings set org.gnome.settings-daemon.plugins.power power-button-action 'nothing' || true
gsettings set org.gnome.desktop.interface icon-theme 'Colloid' || true
gsettings set org.gnome.desktop.interface gtk-theme 'Colloid' || true

echo "=== [11/11] Configuring shell integration in ~/.bashrc ==="
if ! grep -q "devbox global shellenv" ~/.bashrc; then
  cat << 'EOF' >> ~/.bashrc

# --- Devbox, Wayland & CLI Tools ---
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

echo "=== Bonus! Configuring Git & GitHub CLI ==="
git config --global init.defaultBranch main
git config --global pull.rebase false

# Interactive prompt for Git credentials (only if not already set)
if [ -z "$(git config --global user.name || true)" ]; then
  read -rp "Enter your Git name: " GIT_NAME
  git config --global user.name "$GIT_NAME"
fi

if [ -z "$(git config --global user.email || true)" ]; then
  read -rp "Enter your Git email: " GIT_EMAIL
  git config --global user.email "$GIT_EMAIL"
fi

# Authenticate GitHub CLI via browser and link it with Git
if command -v gh &> /dev/null && ! gh auth status &> /dev/null; then
  echo "Starting GitHub authentication..."
  gh auth login -p https -w
  gh auth setup-git
fi


echo "=== Done! Reboot your system to launch tuigreet + Niri. ==="

