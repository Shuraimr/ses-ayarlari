#!/usr/bin/env bash
# Depodaki ayarları sisteme kurar (yeni kurulumda). Var olan dosyaların .yedek kopyasını alır.
set -euo pipefail
cd "$(dirname "$0")"
sudo dnf install -y lsp-plugins-lv2 pipewire-module-filter-chain-lv2 easyeffects
easyeffects -q 2>/dev/null || true
find ev -type f | while read -r f; do
  hedef="$HOME/${f#ev/}"
  mkdir -p "$(dirname "$hedef")"
  [ -f "$hedef" ] && cp "$hedef" "$hedef.yedek"
  cp "$f" "$hedef"; echo "  ${f#ev/}"
done
systemctl --user daemon-reload
systemctl --user enable --now filter-chain.service rubyduck-koruma.service
systemctl --user restart pipewire.service
echo "Bitti. Discord › Ayarlar › Ses ve Görüntü › Çıkış Aygıtı = \"Discord (müziği kısar)\" seç."
