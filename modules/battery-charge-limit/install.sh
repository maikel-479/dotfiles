#!/usr/bin/env bash
# Install the charge-limit script and enable the systemd unit. Asks for sudo.
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

if [ -e /etc/NIXOS ]; then
    cat <<EOF
This is NixOS, where /etc/systemd/system is read-only and managed declaratively.

Add this to configuration.nix instead:

  imports = [ $here/nixos-module.nix ];

then run:

  sudo nixos-rebuild switch

See README.md for details.
EOF
    exit 1
fi

if [ "$(id -u)" -ne 0 ]; then
    exec sudo "$(realpath "$0")" "$@"
fi

install -Dm755 "$here/battery-charge-limit" /usr/local/bin/battery-charge-limit
install -Dm644 "$here/battery-charge-limit.service" /etc/systemd/system/battery-charge-limit.service
install -Dm644 "$here/README.md" /usr/local/share/doc/battery-charge-limit/README.md

systemctl daemon-reload
systemctl enable --now battery-charge-limit.service

echo
systemctl --no-pager --full status battery-charge-limit.service || true
echo
battery-charge-limit status
