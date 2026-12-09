#!/usr/bin/env bash
# LumosOS ISO builder. Run on Debian/Ubuntu:  sudo ./build.sh
# Output: lumosos.iso (flash it with balenaEtcher or Rufus in DD mode)
set -euo pipefail
cd "$(dirname "$0")"
[ "$(id -u)" = 0 ] || { echo "Run with sudo"; exit 1; }
HERE="$PWD"
apt-get update && apt-get install -y live-build imagemagick fonts-dejavu-core
rm -rf work && mkdir work && cd work

lb config --distribution trixie --architectures amd64 \
  --binary-images iso-hybrid --debian-installer none \
  --archive-areas "main contrib non-free non-free-firmware" \
  --bootappend-live "boot=live components quiet splash" \
  --iso-volume LUMOSOS

C=config/includes.chroot
mkdir -p config/package-lists config/hooks/normal \
  $C/usr/share/lumosos/flashcards $C/usr/share/plymouth/themes/lumos \
  $C/etc/skel/.config/autostart

# Packages: desktop, browser engine (Firefox), Wi-Fi, Bluetooth, boot splash
cat > config/package-lists/lumos.list.chroot <<'EOF'
xfce4 lightdm network-manager network-manager-gnome blueman bluez
firefox-esr plank arc-theme papirus-icon-theme pipewire-audio
plymouth plymouth-themes firmware-linux firmware-iwlwifi firmware-realtek
firmware-atheros firmware-misc-nonfree
EOF

# Flashcard app
cp "$HERE/flashcards/index.html" $C/usr/share/lumosos/flashcards/index.html

# Smooth boot animation: logo fades in, then softly pulses
IM=$(command -v magick || command -v convert)
$IM -size 600x600 radial-gradient:'#FFE9A8'-'#0D1230' \
  -gravity center -font /usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf \
  -pointsize 64 -fill '#0D1230' -annotate 0 'Lumos' \
  $C/usr/share/plymouth/themes/lumos/logo.png

cat > $C/usr/share/plymouth/themes/lumos/lumos.plymouth <<'EOF'
[Plymouth Theme]
Name=LumosOS
Description=Lumos boot animation
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/lumos
ScriptFile=/usr/share/plymouth/themes/lumos/lumos.script
EOF

cat > $C/usr/share/plymouth/themes/lumos/lumos.script <<'EOF'
Window.SetBackgroundTopColor(0.05, 0.07, 0.19);
Window.SetBackgroundBottomColor(0.05, 0.07, 0.19);
logo.image = Image("logo.png");
logo.sprite = Sprite(logo.image);
logo.sprite.SetX(Window.GetWidth() / 2 - logo.image.GetWidth() / 2);
logo.sprite.SetY(Window.GetHeight() / 2 - logo.image.GetHeight() / 2);
logo.sprite.SetOpacity(0);
t = 0;
fun refresh() {
  t++;
  if (t < 90) logo.sprite.SetOpacity(t / 90);
  else logo.sprite.SetOpacity(0.8 + 0.2 * Math.Sin((t - 90) / 25));
}
Plymouth.SetRefreshFunction(refresh);
EOF

cat > config/hooks/normal/0100-plymouth.hook.chroot <<'EOF'
#!/bin/sh
plymouth-set-default-theme lumos
update-initramfs -u
EOF
chmod +x config/hooks/normal/0100-plymouth.hook.chroot

# Autostart: flashcards window + bottom dock (taskbar-style)
cat > $C/etc/skel/.config/autostart/flashcards.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Lumos Cards
Exec=firefox --new-window file:///usr/share/lumosos/flashcards/index.html
EOF
cat > $C/etc/skel/.config/autostart/dock.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Dock
Exec=plank
EOF

# Clean light theme and icons for every new session
X=$C/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml
mkdir -p $X
cat > $X/xsettings.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Arc"/>
    <property name="IconThemeName" type="string" value="Papirus"/>
  </property>
</channel>
EOF

lb build
mv live-image-amd64.hybrid.iso "$HERE/lumosos.iso"
echo "Done: $HERE/lumosos.iso"
