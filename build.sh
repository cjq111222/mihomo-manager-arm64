#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
fetch() {
  if ! test -s "$1"; then curl --retry 3 -fLSs "$2" -o "$tmp/download"; mv "$tmp/download" "$1"; fi
  echo "$3  $1" | sha256sum -c -
}
fetch core.gz https://github.com/MetaCubeX/mihomo/releases/download/v1.19.35/mihomo-linux-arm64-v1.19.35.gz c905e5b269be631c0b0335ea23e26693d168f01ffc6bedcd818f6e7fa86fcf94
fetch Country.mmdb https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest/country.mmdb c03dce77031b24ae3fe1aa1c2206cedf8cbbbd0b563002f6e83f71d72a8584aa
root=$tmp/root
lib=$root/usr/lib/mihomo-manager
mkdir -p "$root/DEBIAN" "$lib"
gzip -dc core.gz > "$lib/mihomo"
chmod 755 "$lib/mihomo"
install -Dm755 mihomo-manager "$root/usr/bin/mihomo-manager"
install -Dm644 manager.service "$root/usr/lib/systemd/user/mihomo-manager.service"
install -m644 template.yaml Country.mmdb "$lib"
install -Dm644 README.md "$root/usr/share/doc/mihomo-manager/README.md"
install -Dm644 LICENSE.mihomo "$root/usr/share/doc/mihomo-manager/LICENSE.mihomo"
cat > "$root/DEBIAN/control" <<EOF
Package: mihomo-manager
Version: 1.0.0
Architecture: arm64
Maintainer: cjq111222 <cjq111222@users.noreply.github.com>
Depends: python3 (>= 3.8), python3-yaml, curl, ca-certificates, systemd, dbus-user-session
Recommends: libglib2.0-bin, gsettings-desktop-schemas
Description: ARM64 per-user Mihomo CLI with subscription and desktop proxy management
EOF
out=mihomo-manager_1.0.0_arm64.deb
dpkg-deb --root-owner-group -Zxz -z3 -b "$root" "$out"
sha256sum "$out" > SHA256SUMS
