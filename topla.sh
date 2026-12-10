#!/usr/bin/env bash
# Sistemdeki güncel ses ayarlarını bu depoya kopyalar (commit'ten önce çalıştır).
set -euo pipefail
cd "$(dirname "$0")"
kopyala() { mkdir -p "$(dirname "ev/$1")"; cp "$HOME/$1" "ev/$1"; echo "  $1"; }
echo "Toplanıyor:"
kopyala .config/pipewire/filter-chain.conf.d/50-discord-ducking.conf
kopyala .config/pipewire/pipewire.conf.d/10-allowed-rates.conf
kopyala .config/easyeffects/db/easyeffectsrc
kopyala .local/share/easyeffects/output/Titresim.json
kopyala .local/bin/rubyduck-koruma
kopyala .config/systemd/user/rubyduck-koruma.service
