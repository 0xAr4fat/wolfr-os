#!/bin/bash
# Regenerate all WOLFR OS brand assets from logo/wolfr-os.svg
set -euo pipefail
cd "$(dirname "$0")/../.."
IN=build/config/includes.chroot/usr/share
mkdir -p "$IN/wallpapers/wolfr" "$IN/plymouth/themes/wolfr" "$IN/grub/themes/wolfr" "$IN/icons/hicolor"/{16,24,32,48,64,128,256,512}/apps "$IN/backgrounds" "$IN/sddm/themes/wolfr"

[ -f logo/wolfr-os-white.svg ] || sed 's/fill="#000000"/fill="#FFFFFF"/' logo/wolfr-os.svg > logo/wolfr-os-white.svg
magick -background none logo/wolfr-os.svg -resize 1024x768 /tmp/wolfr-black.png
magick -background none logo/wolfr-os-white.svg -resize 1024x768 /tmp/wolfr-white.png

for s in 16 24 32 48 64 128 256 512; do
  magick -background none logo/wolfr-os.svg -resize ${s}x${s} -gravity center -extent ${s}x${s} -alpha on "PNG32:$IN/icons/hicolor/$s/apps/wolfr-os.png"
  magick -background none logo/wolfr-os-white.svg -resize ${s}x${s} -gravity center -extent ${s}x${s} -alpha on "PNG32:$IN/icons/hicolor/$s/apps/wolfr-os-white.png"
done

magick -size 1920x1080 radial-gradient:'#14324d'-'#03070d' /tmp/wp-dark.png
magick -size 1920x1080 radial-gradient:'#ffffff'-'#dbe7f2' /tmp/wp-light.png
magick /tmp/wolfr-white.png -resize 560x420 /tmp/wolfr-white-wall.png
magick /tmp/wolfr-black.png -resize 560x420 /tmp/wolfr-black-wall.png
magick /tmp/wp-dark.png /tmp/wolfr-white-wall.png -gravity center -composite \
  -fill '#2F6690' -draw 'rectangle 860,830 1060,834' -depth 8 -strip "$IN/wallpapers/wolfr/wolfr-dark.png"
magick /tmp/wp-light.png /tmp/wolfr-black-wall.png -gravity center -composite \
  -fill '#2F6690' -draw 'rectangle 860,830 1060,834' -depth 8 -strip "$IN/wallpapers/wolfr/wolfr-light.png"
cp "$IN/wallpapers/wolfr/wolfr-dark.png" "$IN/plymouth/themes/wolfr/bg.png"
cp "$IN/wallpapers/wolfr/wolfr-dark.png" "$IN/grub/themes/wolfr/bg.png"
magick -background none logo/wolfr-os-white.svg -resize 256x256 "$IN/plymouth/themes/wolfr/logo.png"
magick -background none logo/wolfr-os-white.svg -resize 384x288 "$IN/grub/themes/wolfr/logo.png"
mkdir -p "$IN/wallpapers/wolfr-dark/contents/images" "$IN/wallpapers/wolfr-light/contents/images"
cp "$IN/wallpapers/wolfr/wolfr-dark.png" "$IN/wallpapers/wolfr-dark/contents/images/1920x1080.png"
cp "$IN/wallpapers/wolfr/wolfr-light.png" "$IN/wallpapers/wolfr-light/contents/images/1920x1080.png"
magick "$IN/wallpapers/wolfr/wolfr-dark.png" -quality 92 "$IN/sddm/themes/wolfr/background.jpg"
magick -background none logo/wolfr-os-white.svg -resize 512x384 "$IN/sddm/themes/wolfr/logo-mark.png"
cp "$IN/wallpapers/wolfr/wolfr-dark.png" "$IN/backgrounds/wolfr-dark.png"
cp "$IN/wallpapers/wolfr/wolfr-light.png" "$IN/backgrounds/wolfr-light.png"

# Calamares branding assets
CB=build/config/includes.chroot/usr/share/wolfr/calamares/branding/wolfr
mkdir -p "$CB"
cp "$IN/sddm/themes/wolfr/logo-mark.png" "$CB/logo.png"
magick "$IN/sddm/themes/wolfr/background.jpg" -resize 800x500^ -gravity center -extent 800x500 -depth 8 "$CB/welcome.png"
magick "$IN/sddm/themes/wolfr/background.jpg" -resize 560x315^ -gravity center -extent 560x315 -depth 8 "$CB/slide1.png"
magick "$IN/sddm/themes/wolfr/background.jpg" -resize 560x315^ -gravity west -extent 560x315 -fill '#050A12' -colorize 18 -depth 8 "$CB/slide2.png"
echo "Assets regenerated."
