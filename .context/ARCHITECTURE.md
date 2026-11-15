# Technical Architecture

## 1. Component Architecture

Repository ini mengadopsi pola **Hierarchical Shell Lifecycle & Declarative Dotfile Management**. Konfigurasi dibagi berdasarkan siklus eksekusi Zsh, abstraksi multiplexer/terminal, editor layer, serta bootstrap script yang dapat dieksekusi secara idempoten.

```mermaid
graph TD
    subgraph Host["Host Operating System (macOS / Linux)"]
        Ghostty["Terminal Emulator: Ghostty<br/>(config.ghostty)"]
    end

    subgraph Multiplexer["Terminal Multiplexer Layer"]
        Ghostty -->|PTY / xterm-ghostty| Tmux["Tmux Session (.tmux.conf)"]
        Tmux -->|Allow Passthrough & RGB| KaTmux["ka-tmux Theme Engine"]
    end

    subgraph ZshLifecycle["Zsh Shell Lifecycle"]
        Tmux -->|Exec Login Shell| ZshEnv[".zshenv<br/>(Global PATH & Variables)"]
        ZshEnv --> ZshProfile[".zprofile<br/>(Login, SSH-Agent, Brew)"]
        ZshProfile --> ZshRc[".zshrc<br/>(Interactive, OMZ, Aliases)"]
        ZshRc -.->|Loads if exists| ZshSecret[".zshrc.secret<br/>(Tokens & Private Keys)"]
    end

    subgraph Editor["Editor Layer"]
        ZshRc -->|nv / nvim| NvChad["Neovim (NvChad / init.lua)"]
    end

    subgraph Bootstrap["Installer & Maintenance"]
        Install["install.sh"] -->|Symlinks| Host
        Install -->|Symlinks| ZshLifecycle
        Install -->|Symlinks| Multiplexer
        Install -->|Symlinks| Editor
    end
```

## 2. Request & Execution Flow

### 2.1 Terminal Startup & Shell Initialization
1. **Ghostty Execution**: Membaca [config.ghostty](config.ghostty), menerapkan window geometry, font ligatures (*FiraCode Nerd Font Propo*), tema warna *Ayu*, dan mode fullscreen.
2. **Environment Sourcing (`.zshenv`)**: Dieksekusi untuk setiap pemanggilan subshell. Membersihkan duplications pada `PATH`, mendefinisikan direktori SDK (Node, Go, Java, Flutter, Android, Maven).
3. **Login Shell Phase (`.zprofile`)**:
   - Memeriksa flag `__SSH_AGENT_ALREADY_RUN`.
   - Menjalankan `ssh-agent` jika belum aktif dan menyimpan env ke `~/.ssh/agent-environment`.
   - Memindai semua kunci publik `~/.ssh/*.pub` dan otomatis mendaftarkannya ke agent via `ssh-add` jika belum ada di keyring.
   - Mengaktifkan Homebrew shell environment di macOS (`/opt/homebrew/bin/brew shellenv`).
4. **Interactive Shell Phase (`.zshrc`)**:
   - Menginisialisasi Oh My Zsh dengan tema `agnoster`.
   - Memuat plugin Zsh (`git`, `mvn`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, `you-should-use`, `zsh-bat`).
   - Menerapkan custom aliases (`lsd`, `git`, `flutter`, `php artisan`).
   - Memuat file rahasia lokal `~/.zshrc.secret` jika ada.

### 2.2 Tmux Passthrough, Layout & Graphics Protocol Flow
1. Sesi Tmux berjalan dengan `TERM=tmux-256color` dan overrides `xterm-ghostty:RGB`.
2. Opsi `allow-passthrough on` mengizinkan aplikasi TUI (seperti Neovim atau CLI image viewer) mengirim escape code Kitty Graphics Protocol langsung ke Ghostty.
3. Fitur `set-clipboard on` memetakan OSC 52 sehingga penyalinan teks di dalam Tmux langsung tersinkron ke macOS clipboard.
4. Window splitting (`|` dan `-`) serta pembentukan window baru (`c`) mengikat path ke direktori aktif pane saat ini (`-c "#{pane_current_path}"`).
5. Layout status bar mengadopsi struktur dual-line (`status 2`) di mana baris ke-0 berfungsi sebagai padding-top visual dan baris ke-1 memuat status format.

### 2.3 Remote Podman Smart Dynamic Routing Flow
1. Pemanggilan `p` atau `docker` di macOS memicu fungsi routing pintar `p()`:
   - **Active Path Probing**: Menguji ketersediaan port 8487 pada IP LAN lokal (`192.168.18.10`) atau IP Tailscale Linux (`100.76.97.96`) secara berurutan dengan timeout 1 detik (`nc -z -G 1`).
   - **Dynamic Connection Update**: Menyesuaikan connection URI Podman secara on-the-fly (`ssh://k@<target_ip>:8487/run/user/1000/podman/podman.sock`) jika target aktif berubah.
   - **Host Key Mismatch Auto-Heal**: Helper internal `_p_exec()` secara otomatis membersihkan known_hosts dan menerima SSH host key baru jika mendeteksi key mismatch saat perpindahan rute jaringan.
2. Pada mesin native Linux, pemeriksaan remote dibypass dan langsung mengeksekusi `podman` lokal.

## 3. Concurrency & Resource Management
- **Shell Concurrency**: Model eksekusi Zsh berjalan single-threaded per process surface. Subshell dan external processes dipanggil via fork/exec.
- **SSH Agent Daemon**: Proses `ssh-agent` berjalan persisten di level user session (`SSH_AGENT_PID`), diakses melalui socket Unix domain (`SSH_AUTH_SOCK`).
- **Resource Limits**:
  - Tmux `history-limit` disetel ke `100000` baris.
  - Ghostty `scrollback-limit` disetel ke `10000000` baris dengan background blur dan GPU rendering native.

## 4. Error Handling, Idempotency & Fault Tolerance
- **Strict Execution di Installer**: [install.sh](install.sh) dan utility script menggunakan `set -eo pipefail` atau `set -euo pipefail` serta helper `abort()` untuk mencegah kegagalan silent saat download/symlink dependencies.
- **Idempotency & Dry-Run Standard**:
  - Seluruh script di direktori `setup/` (`docker.sh`, `fc.sh`, `gitsetup.sh`, `idea.sh`) dan [swap.sh](swap.sh) mendukung opsi `-n` / `--dry-run` untuk simulasi nondestruktif serta memverifikasi precondition (mengecek binary terpasang, direktori eksis, atau entri fstab/sysctl) sebelum mutasi diterapkan.
- **Defensive Sourcing**:
  - Pengecekan file eksis `[ -f "$file" ]` diterapkan pada seluruh script sebelum pemanggilan `source` atau eksekusi binary (`brew`, `java_home`, `lsd`, dll.).
  - Di [.zprofile](.zprofile), command `ssh-keygen -lf` dialihkan output error-nya ke `/dev/null` (`2>/dev/null`) agar tidak mencemari terminal jika terdapat symlink kunci yang broken.

## 5. Observability & Telemetry
- **CI Static Analysis**: [.github/workflows/reviewdog.yaml](.github/workflows/reviewdog.yaml) menggunakan GitHub Actions untuk menjalankan `shellcheck` secara otomatis pada setiap pull request melalui `reviewdog`.
- **Runtime Monitoring & Status Telemetry**:
  - Tmux statusline menampilkan session name, jumlah window, active pane title, jam, tanggal, dan indikator host dengan interval refresh 10 detik (`status-interval 10`).
  - Telemetri daya baterai real-time di-poll via [ka-tmux/scripts/battery.sh](ka-tmux/scripts/battery.sh) menggunakan native bash regex dan caching berkas `/tmp/tmux_battery_cache` (TTL 15 detik) untuk meminimalkan wake-up CPU.
  - Metrik sistem menu bar macOS dikelola secara terpisah melalui aplikasi native Stats ([Stats.plist](Stats.plist)).
- **Pre-Commit Security & Syntax Verification Gate**:
  - [.githooks/pre-commit](.githooks/pre-commit) mengeksekusi inspeksi ganda:
    1. Pemindaian statis berbasis Python regex terhadap staged changes untuk memblokir kredensial rahasia dan file terlarang (`.env`, private keys).
    2. Validasi sintaks otomatis lokal menggunakan `zsh -n` dan `shellcheck` pada seluruh staged shell script (`.sh`, `.zsh`, `.zshrc`) sebelum commit diizinkan.

## 6. Data & Domain Boundaries
- **Public vs Secret Boundary**:
  - Semua file konfigurasi umum di-commit publik.
  - Secret lokal, private keys, dan corporate access tokens diisolasi secara ketat di `~/.zshrc.secret` (di-ignore oleh git via `.gitignore`).
  - Kunci SSH pribadi disimpan di `~/.ssh/` (di luar repositori dotfile) dan diload secara dinamis.
