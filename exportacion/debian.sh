#!/usr/bin/env bash
set -euo pipefail
ejecutable=${1:?Indica el ejecutable exportado}
salida=${2:?Indica la ruta del paquete}
version=${3:-0}
if ! dpkg --validate-version "$version"; then
    exit 1
fi
raiz=$(mktemp -d)
trap 'rm -rf "$raiz"' EXIT
install -Dm755 "$ejecutable" "$raiz/usr/games/ascension-of-worlds"
install -d "$raiz/DEBIAN" "$raiz/usr/share/applications"
cat > "$raiz/DEBIAN/control" <<CONTROL
Package: ascension-of-worlds
Version: $version
Architecture: amd64
Maintainer: ZASKAR
Section: games
Priority: optional
Depends: libc6, libstdc++6, libgl1, libx11-6, libxcursor1, libxinerama1, libxrandr2, libxi6
Description: Ascension of Worlds
 Prototipo jugable de exploración individual del primer piso.
CONTROL
cat > "$raiz/usr/share/applications/ascension-of-worlds.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Ascension of Worlds
Exec=/usr/games/ascension-of-worlds
Categories=Game;
Terminal=false
DESKTOP
chmod 755 "$raiz"
dpkg-deb --root-owner-group --build "$raiz" "$salida"
dpkg-deb --info "$salida"
dpkg-deb --contents "$salida"
