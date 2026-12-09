<h1 align="center">🧰 DevKit - Dev Tools Auto Installer</h1>

<p align="center">
  <b>Install toolchain ngoding lengkap sekali klik Linux, macOS (Intel/M1), Windows.</b><br>
  Git, Node.js, PHP + Composer, Python, Go, Rust, Java, MySQL/PostgreSQL, Docker, GitHub CLI, Webinoly.
</p>

<p align="center">
  <img alt="bash" src="https://img.shields.io/badge/shell-bash%20%2B%20powershell-121011?logo=gnu-bash&logoColor=white">
  <img alt="platform" src="https://img.shields.io/badge/platform-Linux%20%7C%20macOS%20%7C%20Windows-informational">
  <img alt="powered by" src="https://img.shields.io/badge/POWERED%20BY-RESTUGBK-ff2d95">
</p>

---

## 💻 Dukungan platform

| Platform | File | Sumber paket |
|---|---|---|
| **Linux** (Debian/Ubuntu, RHEL/CentOS/Rocky/Alma, Fedora, openSUSE, Arch, Alpine) | `devkit.sh` | apt / dnf / yum / zypper / pacman / apk |
| **macOS** (Intel & Apple Silicon M1/M2) | `devkit.sh` | Homebrew (auto-install, auto-detect arch) |
| **Windows** (WSL) | `devkit.sh` | jalanin di dalam WSL (Ubuntu) → sama kaya Linux |
| **Windows** (native) | `devkit.bat` (CMD) **atau** `devkit.ps1` (PowerShell) | winget |

**Sumber resmi & latest:** Node (NodeSource / brew), Composer (getcomposer.org), Docker (get.docker.com / Docker Desktop), GitHub CLI (repo resmi), Homebrew (brew.sh). PHP & Python ambil dari repo bawaan distro (stabil).

## 🚀 Cara pakai

**Ambil scriptnya (git clone):**
```bash
git clone https://github.com/restugbk/devkit
cd devkit
chmod +x devkit.sh
```

**Atau one-liner tanpa clone (Linux/macOS):**
```bash
bash <(curl -fsSL https://raw.githubusercontent.com/restugbk/devkit/main/devkit.sh)
```

### Linux
```bash
sudo bash devkit.sh
```

### macOS (Intel / M1)
```bash
bash devkit.sh      # JANGAN pakai sudo — Homebrew nolak root
```
Kalau Homebrew belum ada, script auto-install dari brew.sh (resmi) & set PATH sesuai chip (M1 `/opt/homebrew`, Intel `/usr/local`).

### Windows — pilih salah satu
**a) Lewat WSL (disaranin, paling lengkap):**
```powershell
wsl --install            # kalau belum ada WSL (butuh restart)
```
Lalu di dalam Ubuntu WSL: `sudo bash devkit.sh`

**b) Native via CMD (paling gampang, tanpa PowerShell):**
```
Dobel-klik devkit.bat  (atau di CMD: devkit.bat)
```

**c) Native via PowerShell:**
```powershell
# buka PowerShell as Administrator
powershell -ExecutionPolicy Bypass -File devkit.ps1
```

## 📋 Menu (devkit.sh)

```
── INSTALL ──
[1] Base tools           [6] Docker (+ Desktop di mac)
[2] Node.js + npm        ── BAHASA & DATABASE ──
[3] PHP + Composer       [7] Go     [8] Rust    [9] Java/JDK
[4] Python 3 + pip       [10] MySQL/MariaDB   [11] PostgreSQL
[5] GitHub CLI (gh)      ── HOSTING ──
                         [12] Webinoly (Ubuntu/Debian)
── BULK & LAIN ──
[13] Install dev stack inti (1-6)
[14] Cek versi tool      [15] Konfigurasi Git      [0] Keluar
```

> Menu `devkit.bat` / `devkit.ps1` (Windows) isinya sama, nomornya nyesuaiin.

> **Webinoly** = stack server hosting (Nginx+PHP+MySQL untuk WordPress/PHP site), **Ubuntu/Debian only**. Beda tujuan sama tool dev lain; jangan jalan bareng webserver lain (bentrok port 80/443).

## 📝 Catatan

- Node.js default **LTS 22**, bisa diganti pas install.
- Setelah install Node (Linux/mac), buka shell baru biar `corepack`/`yarn`/`pnpm` kebaca.
- **Windows native**: Docker Desktop & sebagian paket butuh **Run as Administrator**. Buat PHP+Composer di Windows, kalau winget PHP gagal, paling gampang pakai **[Laragon](https://laragon.org)** (bundle PHP+Composer+Node+MySQL).
- Manajemen Docker lengkap (versi, rootless, monitoring) → pakai **[docker-manager](https://github.com/restugbk/docker-manager)**.

---

<p align="center">
  <sub>Made with ☕ by <a href="https://github.com/restugbk">RESTUGBK</a></sub>
</p>
