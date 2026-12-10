# ses-ayarlari

Fedora + PipeWire ses ayarlarım: Easy Effects "Titresim" ön ayarı (GamePower Kizaru kulaklık) ve
**Discord'da biri konuşunca bütün sistem sesinin otomatik kısılması** (Discord'un "Zayıflatma" ayarı Linux'ta yok).

## Ses yolu

```
uygulamalar → Easy Effects (Titresim) → "Sistem sesi (Discord'da kısılır)" ─→ FL/FR ─┐
Discord sesli sohbet → "Discord (müziği kısar)" ─────────────────────────→ RL/RR ─┤
                                Ducking: LSP sidechain compressor + karıştırıcı → seçili çıkış aygıtı
```

Compressor'ün ana girişi sistem sesi, tetiği (sidechain) Discord'un sesi. Discord sessizken müziğe dokunmaz;
biri konuşunca sistem sesi kısılır, konuşma bitince geri gelir. Discord'un sesi kısılmaz.
Hiçbir şey çalmıyorsa PipeWire düğümleri askıya alır (ses akarken ~%0,8 CPU, 30 MB).

## Dosyalar (`ev/` = ev dizini)

| Dosya | Ne işe yarar |
|---|---|
| `.config/pipewire/filter-chain.conf.d/50-discord-ducking.conf` | Ducking filtresi + iki sanal çıkış (asıl ayarlar) |
| `.config/pipewire/pipewire.conf.d/10-allowed-rates.conf` | 44.1/48 kHz: gereksiz örnekleme dönüşümü yok |
| `.config/easyeffects/db/easyeffectsrc` | Easy Effects çıkışı = `rubyduck_sistem`, Discord ve filtre hariç listede |
| `.local/share/easyeffects/output/Titresim.json` | EQ + stereo tools + limiter ön ayarı |

## Kurulum

```bash
./kur.sh
```

Sonra **Discord › Ayarlar › Ses ve Görüntü › Çıkış Aygıtı = "Discord (müziği kısar)"** (şart; otomatik yönlendirme
kuralı Discord sesten çıkıp girince tutmuyor).

Filtre çıkışı sistemin seçili (varsayılan) aygıtını izler: panelden kulaklık/hoparlör değiştirmek yeter.
Kısma yalnızca **Easy Effects açıkken** çalışır (sistem sesi filtreye Easy Effects üzerinden gelir).

Sanal aygıtları (`rubyduck_in`, `rubyduck_sistem`, `rubyduck_discord`, `easyeffects_sink`) ses panelinden gizle:
varsayılan yapılırlarsa ses döngüye girer. DankMaterialShell'de: `~/.local/state/dms/session.json` →
`"hiddenOutputDeviceNames": ["rubyduck_in", "rubyduck_sistem", "rubyduck_discord", "easyeffects_sink"]`.

## Ayarlamak

`50-discord-ducking.conf` içinde, sonra `systemctl --user restart filter-chain.service`
(Discord'un akışı hoparlöre düşerse seste çık-gir):

- `cr` oran (3): büyüdükçe daha çok kısar (8 fazla sertti)
- `al` eşik (0.01 = −40 dB): küçüldükçe daha kısık sese tepki verir
- `at` 40 ms kısma hızı · `hold` 200 ms · `rt` 450 ms geri gelme

## Güncellemek

```bash
./topla.sh && git add -A && git commit -m "Ses ayarları güncellendi" && git push
```

## Tuzaklar

- Stereo akışı 4 kanallı sink'e doğrudan bağlamak bir kanalı düşürüyor → araya stereo loopback.
- Kanal adı `AUX0/AUX1` olunca filtreye ses ulaşmıyor; `RL/RR` çalışıyor.
- PipeWire'ın builtin `noisegate`'inde tetik girişi yok → `pipewire-module-filter-chain-lv2` şart.
- Easy Effects hariç listesini ön ayardan değil `easyeffectsrc`'deki `blocklist`'ten okuyor; `application.name`
  (`rubyduck`) ile eşleşmiyor, filtre çıkışı için `Ducking` / `rubyduck_out` adları gerekli. Yoksa Easy Effects
  filtre çıkışını kendine çeker → döngü.
- `node.dont-reconnect` kullanma: filtre çıkışını iki aygıta birden bağlı bırakıyor, loopback'lerde ise bağlantı bir an
  kopunca loopback kendini kapatıyor ("Discord (müziği kısar)" ortadan kayboldu).
- Filtre servisi yeniden başlarsa Easy Effects "Sistem sesi"ne kendiliğinden bağlanmıyor: Easy Effects'i yeniden aç ya da
  `pw-link ee_soe_output_level:output_FL rubyduck_sistem:playback_FL` (FR için de).

## Kapatmak

```bash
systemctl --user disable --now filter-chain.service
```

Discord çıkış aygıtını ve Easy Effects çıkışını kulaklığa geri al.
