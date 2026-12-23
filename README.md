# spammer
<div align="center">

```text
  ______   _______    ______   __       __  __       __  ________  _______  
 /      \ /       \  /      \ /  \     /  |/  \     /  |/        |/       \ 
/$$$$$$  |$$$$$$$  |/$$$$$$  |$$  \   /$$ |$$  \   /$$ |$$$$$$$$/ $$$$$$$  |
$$ \__$$/ $$ |__$$ |$$ |__$$ |$$$  \ /$$$ |$$$  \ /$$$ |$$ |__    $$ |__$$ |
$$      \ $$    $$/ $$    $$ |$$$$  /$$$$ |$$$$  /$$$$ |$$    |   $$    $$< 
 $$$$$$  |$$$$$$$/  $$$$$$$$ |$$ $$ $$/$$ |$$ $$ $$/$$ |$$$$$/    $$$$$$$  |
/  \__$$ |$$ |      $$ |  $$ |$$ |$$$/ $$ |$$ |$$$/ $$ |$$ |_____ $$ |  $$ |
$$    $$/ $$ |      $$ |  $$ |$$ | $/  $$ |$$ | $/  $$ |$$       |$$ |  $$ |
 $$$$$$/  $$/       $$/   $$/ $$/      $$/ $$/      $$/ $$$$$$$$/ $$/   $$/ 
```

**Nama Project** — satu baris deskripsi singkat.

[![Python](https://img.shields.io/badge/Python-3.14-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![Encrypted](https://img.shields.io/badge/Encryption-AES--256--GCM-2ECC71?style=for-the-badge&logo=letsencrypt&logoColor=white)](#-encryption)
[![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20macOS%20%7C%20Termux-000000?style=for-the-badge&logo=linux&logoColor=white)](https://termux.dev/)
[![License](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)](LICENSE)

</div>

---

## Tentang

Jelaskan 2–3 kalimat: apa yang dilakukan tool ini, untuk siapa, masalah apa yang diselesaikan.

> **Scope of Use** — tool ini dirancang untuk dijalankan **hanya pada sistem yang kamu miliki atau punya izin tertulis**.

---

## 🐍 Python

<div align="center">

```text
          __             __   __
         /  \           |  \ |  |
        /    \  ______  |  | |  |  ______   _______
       /  /\  \/      \ |  |_|  | /      \ /       \
      /  /  \ /  $$$$$$ \|  ___  |/  $$$$$$ |  $$$$$$
     /  /__/  \  $$ |   |  |   |  |  $$ |  | $$ |  $$
    /  ______  \ $$ |   |  |   |  |  $$ |  | $$ |  $$
   /  /      \  \$$ |   |  |   |  |  $$$$$$ |  $$$$$$
  /__/        \__\\__|   |__|   |__|\\______/ \\______/
```

</div>

Project ini ditulis dengan **Python 3.14**, memanfaatkan fitur terbaru seperti type hints yang lebih ketat, `pathlib` sebagai default, dan peningkatan performa interpreter.

### Kenapa Python 3.14?

| Alasan | Detail |
|---|---|
| **Performa** | Interpreter lebih cepat dibanding 3.10–3.12 |
| **Type system** | Anotasi lebih kaya, `TypedDict` & `Protocol` matang |
| **Standard library** | `tomllib`, `zoneinfo`, `graphlib` sudah built-in |
| **Dukungan jangka panjang** | Rilis stabil, banyak library sudah kompatibel |

### Instalasi Python 3.14

```bash
# Linux (via deadsnakes / pyenv)
pyenv install 3.14.0 && pyenv global 3.14.0

# macOS
brew install python@3.14

# Termux
pkg install python
pkg upgrade python-pip
```

---

## 🔐 Encryption

Project ini menyertakan modul enkripsi untuk melindungi data sensitif (token, kredensial, payload) baik saat transit maupun saat disimpan.

### Algoritma yang dipakai

| Layer | Algoritma | Kegunaan |
|---|---|---|
| **At-rest** | AES-256-GCM | Enkripsi file konfigurasi, token, cache sesi |
| **In-transit** | TLS 1.3 | Komunikasi ke server |
| **Key derivation** | PBKDF2-HMAC-SHA256 / Argon2id | Dari passphrase ke kunci enkripsi |
| **Integrity** | HMAC-SHA256 | Verifikasi integritas payload |

### Cara pakai

```bash
# Generate kunci baru (AES-256)
make keygen

# Enkripsi file konfigurasi
make encrypt FILE=.env

# Dekripsi
make decrypt FILE=.env.enc

# Rotasi kunci
make rekey
```

Atau via CLI langsung:

```bash
python3 -m src.crypto encrypt --in secret.txt --out secret.txt.enc
python3 -m src.crypto decrypt --in secret.txt.enc --out secret.txt
```

### Format file terenkripsi

```text
ENV1|<base64-salt>|<base64-nonce>|<base64-ciphertext>|<base64-tag>
 │       │             │                │              │
 │       │             │                │              └─ GCM auth tag (16 byte)
 │       │             │                └──────────────── ciphertext
 │       │             └───────────────────────────────── nonce (12 byte)
 │       └─────────────────────────────────────────────── salt (16 byte)
 └─────────────────────────────────────────────────────── magic + version
```

### Key management

| Lokasi | Isi | Catatan |
|---|---|---|
| `~/.config/<app>/key` | Master key (32 byte, hex) | `chmod 600` wajib |
| `~/.config/<app>/key.bak` | Backup | Simpan di tempat terpisah |
| `.env` | Passphrase (opsional) | **Jangan** commit ke git |

> ⚠️ **Jangan pernah** commit file `.key`, `.env`, atau `*.enc` berisi data asli ke repository publik.

### Rotasi & backup

```bash
# Backup kunci sebelum rotasi
cp ~/.config/<app>/key ~/.config/<app>/key.bak

# Rotasi (dekripsi ulang semua file dengan kunci baru)
make rekey

# Verifikasi integritas
make verify
```

### Threat model singkat

| Dilindungi | Tidak dilindungi |
|---|---|
| Pencurian file di disk (at-rest) | Memory dump saat runtime |
| Sniffing jaringan (via TLS) | Compromised host (root access) |
| Tampering payload (via HMAC/GCM tag) | Phishing passphrase |

---

## Fitur

- **Bootstrap TUI** — pre-flight check `init → python → network → server → deps`
- **Enkripsi AES-256-GCM** — untuk data sensitif di disk
- **TLS 1.3** — wajib untuk semua komunikasi keluar
- **Universal** — Termux, Linux, macOS, WSL
- **Fail-fast** — mismatch versi / network / server langsung abort

---

## Preview

```text
$ make run

  ======================================================================
  [ ASCII banner ]
  ======================================================================

  [INIT   ] [==============================] 100%  [ OK ] terminal cleared
  [PYTHON ] [==============================] 100%  [ OK ] version 3.14
  [NETWORK] [==============================] 100%  [ OK ] reachable (https)
  [SERVER ] [==============================] 100%  [ OK ] https://example.com (HTTP 200)
  [DEPS   ] [==============================] 100%  [ OK ] dependencies present
  [CRYPTO ] [==============================] 100%  [ OK ] key loaded, AES-256-GCM ready

  [ PASS ] all checks passed -> launching
```

---

## Instalasi

### Prasyarat

| Komponen | Versi | Catatan |
|---|---|---|
| Python | ≥ 3.14 | wajib, cek otomatis di bootstrap |
| Bash | ≥ 4 | untuk `bootstrap.sh` |
| GNU Make | ≥ 3.82 | untuk `.RECIPEPREFIX` |
| curl | any | fallback ke `ping` |
| OpenSSL | ≥ 3.0 | untuk AES-256-GCM (biasanya sudah ada) |

### Langkah

```bash
git clone https://github.com/<user>/<repo>.git
cd <repo>
make install
make keygen
```

### Termux

```bash
pkg install python make curl bash openssl
pkg upgrade python-pip
```

---

## Penggunaan

| Perintah | Fungsi |
|---|---|
| `make run` | bootstrap + jalankan tool |
| `make install` | install dependency (Termux-aware) |
| `make keygen` | generate master key (AES-256) |
| `make encrypt FILE=.env` | enkripsi file |
| `make decrypt FILE=.env.enc` | dekripsi file |
| `make rekey` | rotasi kunci |
| `make run ARGS='--verbose'` | argumen tambahan |

### Environment variables

| Variabel | Default | Keterangan |
|---|---|---|
| `TOKEN` | _(kosong)_ | autentikasi |
| `SERVER_URL` | `https://example.com` | endpoint target |
| `ENCRYPTION_KEY` | `~/.config/<app>/key` | path master key |
| `VERBOSE` | `0` | set `1` untuk log detail |

---

## Struktur Project

```text
.
├── Makefile
├── bootstrap.sh
├── src/
│   ├── __init__.py
│   ├── main.py            # entry point
│   ├── crypto.py          # AES-256-GCM + KDF
│   ├── keygen.py          # generate & rotasi kunci
│   └── utils.py
├── tests/
│   └── test_crypto.py
├── .env.example
├── .gitignore             # *.key, *.enc, .env
└── README.md
```

---

## Troubleshooting

| Masalah | Penyebab | Solusi |
|---|---|---|
| `Python 3.14 required` | versi mismatch | pasang Python 3.14 atau `PY_VERSION=3.12 make run` |
| `key not found` | belum `make keygen` | jalankan `make keygen` |
| `GCM tag mismatch` | file korup / kunci salah | restore backup kunci, cek `make verify` |
| `Permission denied` | skrip belum executable | `chmod +x bootstrap.sh` |

---

## Legal

Tool ini disediakan **apa adanya** tanpa jaminan apa pun. Pengguna bertanggung jawab penuh atas kepatuhan hukum setempat, izin akses ke sistem yang diuji, dan tidak menggunakan tool untuk aktivitas yang merugikan pihak lain. Lihat `LICENSE`.

---

<div align="center">

**[⬆ kembali ke atas](#)** · dibuat dengan 🐍 `Python`, `bash`, dan `ANSI`

</div>
