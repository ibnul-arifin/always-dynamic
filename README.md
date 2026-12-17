# Always Dynamic Bar (XOS 17) v2.1

Modul KernelSU/Magisk untuk Dynamic Island ala iponng yang selalu tampil di
XOS 17 (Android 17). Versi ini **kembali ke tampilan awal**: kapsul **hitam
polos**, hanya ditambah **border glass tipis** dan kilau halus di pinggir.

- Tanpa waveform, lensa, logo, teks, atau animasi.
- Tidak merespon tap; sentuhan diteruskan ke UI di bawahnya.
- Tetap tampil di portrait **dan** landscape, terkunci di posisi fisik cutout:
  portrait di tengah atas (horizontal), landscape di **sisi kiri tengah**
  (vertikal, ikut memutar).
- Ukuran, border, posisi, on/off, kehitaman, dan efek glass bisa diatur lewat
  **WebUI** (frostglass, aksen lavender) tanpa rebuild APK.

Package: `com.always.dynamicbar`. Tidak ada branding lama.

## Cara kerja

Modul memasang companion app `com.always.dynamicbar`, memberi izin overlay
lewat `appops`, lalu menjalankannya sebagai foreground service. App menggambar
satu window overlay berupa kapsul hitam dengan border glass tipis.

Native Dynamic Bar XOS tetap berjalan di lapisan SystemUI di atas overlay,
jadi media/timer/charging native tidak diubah.

## WebUI

Buka modul **Always Dynamic Bar** di KernelSU Manager, lalu pilih tab **WebUI**.
Tersedia:

- Toggle **Aktif** dan **Landscape**.
- Slider: lebar, tinggi, border, `x`, `y`, kehitaman (`darkness`), efek glass
  (`glass`).
- Preview langsung (portrait horizontal / landscape vertikal di sisi kiri).
- Preset: Kecil, Default, Lebar, Tipis.
- Tombol **Terapkan**, **Muat**, **Reset**.

Perubahan ditulis ke config aktif lalu `apply.sh` dipanggil otomatis — tidak
perlu reboot. WebUI memakai API `exec`/`toast` KernelSU, jadi semua akses
dilakukan sebagai root oleh manager.

## Pasang

1. Buka KernelSU Manager.
2. Install `AlwaysDynamicBar-v2.1.zip`.
3. Reboot (disarankan).

Installer otomatis memasang app baru, menghapus app lama, dan membuang modul
lama supaya tidak dobel.

Tanpa reboot:

```sh
su -c 'am start-foreground-service -n com.always.dynamicbar/.IslandService'
```

## Config

Default: `/data/adb/modules/always_dynamic_bar/config.prop`.
Override yang lebih mudah diedit: `/sdcard/Alarms/always.dynamic.bar.conf`
(kalau ada, file ini yang dipakai).

```properties
width=132
height=41
border=20
x=0
y=6
enabled=1
landscape=1
tap_expand=0
auto_collapse_ms=5000
darkness=100
glass=100
```

| Key | Fungsi |
| --- | --- |
| `width` | Lebar kapsul, 60–300 dp. |
| `height` | Tinggi kapsul, 20–100 dp. |
| `border` | Sudut membulat di kedua sisi (dp), maksimal setengah tinggi. `radius` juga diterima sebagai alias. |
| `x` | Portrait: geser horizontal. Landscape: geser vertikal di sisi kiri. |
| `y` | Jarak dari pinggir: atas di portrait, kiri di landscape. |
| `enabled` | `0` = sembunyikan kapsul; service tetap hidup. |
| `landscape` | `1` = tetap tampil di landscape; `0` = sembunyikan. |
| `tap_expand` / `auto_collapse_ms` | Diterima untuk kompatibilitas, tetapi diabaikan karena mode statis. |
| `darkness` | Kehitaman kapsul, `0`–`100`. `100` = hitam solid. |
| `glass` | Intensitas border/kilau glass, `0`–`100`. `100` = efek penuh. |

Nilai boolean menerima `1/0`, `on/off`, `true/false`, `ya/tidak`.

Terapkan tanpa reboot:

```sh
su -c 'sh /data/adb/modules/always_dynamic_bar/apply.sh'
```

> Sebelum reboot pertama setelah install:
> `su -c 'sh /data/adb/modules_update/always_dynamic_bar/apply.sh'`

## Catatan

- Window dibuat `NOT_TOUCHABLE`, jadi tidak mengganggu status bar maupun app.
- Posisi landscape terkunci di sisi kiri tengah (posisi fisik cutout portrait
  setelah layar diputar), bukan di atas.
- Overlay tidak tampil di atas lockscreen; setelah dibuka langsung muncul.
- Config disimpan di penyimpanan device-protected app, terbaca saat boot.

## Uninstall

Uninstall modul dari KernelSU Manager. `uninstall.sh` menghentikan service dan
menghapus companion app.

## Log

```sh
su -c 'cat /data/local/tmp/alwaysdynamicbar.log'
su -c 'logcat -d -s AlwaysDynamicBar:*'
```

Butuh `aapt2`, `d8`, `apksigner`, `openjdk-17`, dan `android.jar` (API 35).
